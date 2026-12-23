//
//  pushlog
//  face_tracking_service.dart
//
//  Created by Ngonidzashe Mangudya on 2026/08/21.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//

import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:pushlog/live/models/face_rep_counter.dart';
import 'package:pushlog/live/models/face_tracking_snapshot.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// Counts push-ups from the front camera while the phone lies screen-up on
/// the floor.
///
/// This is the arrangement the feature was always built around — phone down,
/// face descending toward it — and the one the TrueDepth tracker it replaces
/// used. The difference is what reads the distance: TrueDepth face tracking
/// only ever ran on iPhones with a depth camera and left Android with no
/// automatic counting at all, whereas apparent face size works on any front
/// camera. See [FaceRepCounter] for why size is a sound proxy for distance.
///
/// Frames never leave the device.
class FaceTrackingService {
  FaceTrackingService({
    FaceRepCounter? counter,
    Future<List<CameraDescription>> Function() cameras = availableCameras,
    CameraController Function(CameraDescription) openCamera = controllerFor,
    FaceDetector Function() openDetector = newDetector,
    DateTime Function() clock = DateTime.now,
  }) : _counter = counter ?? FaceRepCounter(),
       _cameras = cameras,
       _openCamera = openCamera,
       _openDetector = openDetector,
       _now = clock;

  final FaceRepCounter _counter;
  final Future<List<CameraDescription>> Function() _cameras;
  final CameraController Function(CameraDescription) _openCamera;
  final FaceDetector Function() _openDetector;
  final DateTime Function() _now;
  final _controllerStream = StreamController<FaceTrackingSnapshot>.broadcast();

  FaceDetector? _detector;
  CameraController? _camera;
  CameraDescription? _description;
  FaceTrackingSnapshot _snapshot = const FaceTrackingSnapshot();
  bool _isCounting = false;

  /// Guards against queueing frames faster than the model can clear them.
  /// Without it the stream backs up within seconds and latency grows without
  /// bound.
  bool _isBusy = false;

  Stream<FaceTrackingSnapshot> get snapshots => _controllerStream.stream;

  FaceTrackingSnapshot get snapshot => _snapshot;

  /// The live controller, for rendering a preview. Null until [start].
  CameraController? get cameraController => _camera;

  static CameraController controllerFor(CameraDescription camera) =>
      CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.nv21
            : ImageFormatGroup.bgra8888,
      );

  /// The defaults are exactly what is wanted: fast mode, and no landmarks,
  /// contours, expressions or cross-frame identities. Only the width of the
  /// box matters here, and each of those extras costs frame rate that rep
  /// timing depends on.
  static FaceDetector newDetector() =>
      FaceDetector(options: FaceDetectorOptions());

  /// Opens the front camera and begins looking for a face.
  Future<FaceTrackingSnapshot> start() async {
    if (_camera != null) return _snapshot;
    _emit(_snapshot.copyWith(phase: FaceTrackingPhase.starting));

    final List<CameraDescription> cameras;
    try {
      cameras = await _cameras();
    } on CameraException {
      return _emit(_snapshot.copyWith(phase: FaceTrackingPhase.unavailable));
    }
    if (cameras.isEmpty) {
      return _emit(_snapshot.copyWith(phase: FaceTrackingPhase.unavailable));
    }

    // Front camera: the phone is face-up on the floor beneath the user, so
    // the rear lens is pointed at the ground.
    final description = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );
    _description = description;

    final camera = _openCamera(description);

    try {
      await camera.initialize();
      // A phone lying flat has no meaningful portrait or landscape, and what
      // the sensors report for it is arbitrary. Pinning the orientation
      // makes the rotation handed to the detector deterministic instead —
      // and it has to be right, because a face fed in sideways usually is
      // not detected at all.
      await camera.lockCaptureOrientation(DeviceOrientation.portraitUp);
    } on CameraException catch (error) {
      final denied =
          error.code == 'CameraAccessDenied' ||
          error.code == 'CameraAccessDeniedWithoutPrompt' ||
          error.code == 'CameraAccessRestricted';
      return _emit(
        _snapshot.copyWith(
          phase: denied
              ? FaceTrackingPhase.permissionDenied
              : FaceTrackingPhase.unavailable,
        ),
      );
    }

    _camera = camera;
    _detector = _openDetector();
    _counter.reset();
    _isCounting = false;

    await camera.startImageStream(_onFrame);
    return _emit(
      _snapshot.copyWith(
        phase: FaceTrackingPhase.searching,
        marks: const [],
      ),
    );
  }

  /// Starts counting toward a session, discarding any reps that happened
  /// while the user was getting into position. The calibrated range is kept.
  FaceTrackingSnapshot beginCounting() {
    if (!_snapshot.isReadyToCount) return _snapshot;
    _counter.startSession();
    _isCounting = true;
    return _emit(
      _snapshot.copyWith(
        phase: FaceTrackingPhase.counting,
        marks: const [],
      ),
    );
  }

  /// Throws away the calibrated range so the next held position sets a new
  /// one, keeping the reps already counted.
  FaceTrackingSnapshot recalibrate() {
    _counter.recalibrate();
    return _emit(
      _snapshot.copyWith(
        phase: FaceTrackingPhase.calibrating,
        issue: FaceRepIssue.holdStill,
      ),
    );
  }

  /// Holds counting without tearing the camera down, so resuming is instant.
  FaceTrackingSnapshot pause() {
    if (!_snapshot.isRunning || _snapshot.isPaused) return _snapshot;
    return _emit(_snapshot.copyWith(phase: FaceTrackingPhase.paused));
  }

  FaceTrackingSnapshot resume() {
    if (!_snapshot.isPaused) return _snapshot;
    return _emit(
      _snapshot.copyWith(
        phase: _isCounting
            ? FaceTrackingPhase.counting
            : FaceTrackingPhase.searching,
      ),
    );
  }

  /// Adds reps the camera missed. Unlike the old bridge this honours the
  /// amount asked for rather than always adding one.
  FaceTrackingSnapshot addManualReps(int count) {
    if (count <= 0) return _snapshot;
    _counter.addManual(count);
    return _emit(
      _snapshot.copyWith(
        marks: [
          ..._snapshot.marks,
          for (var rep = 0; rep < count; rep++) RepMark.byHand,
        ],
      ),
    );
  }

  /// Takes back a rep that turned out to be the phone being picked up.
  void dropLastRep() {
    final marks = _snapshot.marks;
    if (marks.isEmpty) return;
    _emit(_snapshot.copyWith(marks: marks.sublist(0, marks.length - 1)));
  }

  /// Stops the camera and returns the final count.
  Future<FaceTrackingSnapshot> stop() async {
    final camera = _camera;
    _camera = null;
    _isCounting = false;
    if (camera != null) {
      if (camera.value.isStreamingImages) {
        try {
          await camera.stopImageStream();
        } on CameraException {
          // Already torn down; the dispose below is what matters.
        }
      }
      await camera.dispose();
    }
    await _detector?.close();
    _detector = null;
    return _snapshot;
  }

  Future<void> dispose() async {
    await stop();
    await _controllerStream.close();
  }

  Future<void> _onFrame(CameraImage image) async {
    if (_isBusy || _snapshot.isPaused) return;
    final detector = _detector;
    final description = _description;
    if (detector == null || description == null) return;

    _isBusy = true;
    try {
      final input = _toInputImage(image, description);
      if (input == null) return;

      final faces = await detector.processImage(input);
      // Paused or stopped while this frame was being read. Carrying on with
      // it would undo that.
      if (_snapshot.isPaused || !identical(detector, _detector)) return;
      final face = _nearestFace(faces);
      final tick = _counter.update(
        timestamp: _now(),
        faceWidth: face?.boundingBox.width,
        frameWidth: image.width.toDouble(),
      );

      _emit(
        _snapshot.copyWith(
          phase: _phaseFor(tick),
          marks: tick.countedRep
              ? [
                  ..._snapshot.marks,
                  RepMark.measured(
                    depth: tick.depth ?? RepMark.shallowest,
                    time: tick.repTime,
                  ),
                ]
              : _snapshot.marks,
          issue: tick.issue,
          closeness: tick.sizeRatio ?? _snapshot.closeness,
          isDown: tick.phase == FaceRepPhase.down,
          isMissedRep: tick.missedRep,
        ),
      );
    } on PlatformException {
      // A dropped frame is not worth surfacing; the next one will land.
    } finally {
      _isBusy = false;
    }
  }

  /// Which UI phase a counter tick lands in.
  ///
  /// Only [beginCounting] may move into counting, so a rep thrown while the
  /// user is still setting up never lands in a session.
  FaceTrackingPhase _phaseFor(FaceRepTick tick) {
    if (_isCounting) return FaceTrackingPhase.counting;
    if (tick.issue == FaceRepIssue.notVisible) {
      return FaceTrackingPhase.searching;
    }
    return tick.isCalibrated
        ? FaceTrackingPhase.ready
        : FaceTrackingPhase.calibrating;
  }

  /// The largest face in frame, which is the closest one — the user, not
  /// somebody walking past in the background.
  Face? _nearestFace(List<Face> faces) {
    if (faces.isEmpty) return null;
    return faces.reduce((a, b) {
      final areaA = a.boundingBox.width * a.boundingBox.height;
      final areaB = b.boundingBox.width * b.boundingBox.height;
      return areaB > areaA ? b : a;
    });
  }

  /// Wraps a camera frame for ML Kit.
  ///
  /// The plugin only accepts single-plane NV21 on Android and BGRA8888 on
  /// iOS, which is why the controller is configured with those formats up
  /// front rather than converting here.
  InputImage? _toInputImage(CameraImage image, CameraDescription description) {
    final rotation = _rotationFor(description);
    if (rotation == null) return null;

    final format = InputImageFormatValue.fromRawValue(image.format.raw as int);
    if (format == null) return null;
    if (image.planes.length != 1) return null;

    final plane = image.planes.first;
    return InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
  }

  /// Capture orientation is locked to portrait in [start], so the device
  /// contributes no rotation of its own and only the sensor's mounting
  /// matters.
  InputImageRotation? _rotationFor(CameraDescription description) {
    if (Platform.isIOS) {
      return InputImageRotationValue.fromRawValue(
        description.sensorOrientation,
      );
    }
    return InputImageRotationValue.fromRawValue(
      description.sensorOrientation % 360,
    );
  }

  FaceTrackingSnapshot _emit(FaceTrackingSnapshot next) {
    _snapshot = next;
    if (!_controllerStream.isClosed) _controllerStream.add(next);
    return next;
  }
}
