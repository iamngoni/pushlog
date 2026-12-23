//
//  pushlog
//  face_tracking_service_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pushlog/live/models/face_tracking_snapshot.dart';
import 'package:pushlog/live/services/face_tracking_service.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

class _MockCamera extends Mock implements CameraController {}

class _MockDetector extends Mock implements FaceDetector {}

class _MockInput extends Mock implements InputImage {}

class _MockFace extends Mock implements Face {}

class _MockFrame extends Mock implements CameraImage {}

class _MockFormat extends Mock implements ImageFormat {}

class _MockPlane extends Mock implements Plane {}

void main() {
  const front = CameraDescription(
    name: 'front',
    lensDirection: CameraLensDirection.front,
    sensorOrientation: 270,
  );

  late _MockCamera camera;
  late _MockDetector detector;
  late FaceTrackingService service;
  late void Function(CameraImage) onFrame;
  late DateTime now;

  /// A frame as an iPhone hands it over. What is in it does not matter, the
  /// detector is a stand-in.
  final frame = _MockFrame();
  final format = _MockFormat();
  final plane = _MockPlane();
  when(() => format.raw).thenReturn(1111970369);
  when(() => plane.bytes).thenReturn(Uint8List(4));
  when(() => plane.bytesPerRow).thenReturn(1920);
  when(() => frame.format).thenReturn(format);
  when(() => frame.width).thenReturn(480);
  when(() => frame.height).thenReturn(640);
  when(() => frame.planes).thenReturn([plane]);

  List<Face> faceOf(double width) {
    final face = _MockFace();
    when(() => face.boundingBox).thenReturn(
      Rect.fromLTWH(0, 0, width, width),
    );
    return [face];
  }

  setUpAll(() => registerFallbackValue(_MockInput()));

  setUp(() async {
    now = DateTime(2026, 12, 23, 7);
    camera = _MockCamera();
    detector = _MockDetector();
    when(camera.initialize).thenAnswer((_) async {});
    when(
      () => camera.lockCaptureOrientation(any()),
    ).thenAnswer((_) async {});
    when(() => camera.startImageStream(any())).thenAnswer((call) async {
      onFrame = call.positionalArguments.first as void Function(CameraImage);
    });
    when(camera.stopImageStream).thenAnswer((_) async {});
    when(camera.dispose).thenAnswer((_) async {});
    when(() => camera.value).thenReturn(
      const CameraValue.uninitialized(front).copyWith(isStreamingImages: true),
    );
    when(detector.close).thenAnswer((_) async {});
    service = FaceTrackingService(
      cameras: () async => const [front],
      openCamera: (_) => camera,
      openDetector: () => detector,
      clock: () => now,
    );
  });

  tearDown(() => service.dispose());

  Future<void> see(double? width) async {
    now = now.add(const Duration(milliseconds: 600));
    when(
      () => detector.processImage(any()),
    ).thenAnswer((_) async => width == null ? const [] : faceOf(width));
    onFrame(frame);
    await pumpEventQueue();
  }

  /// Gets a set going, with the person at the top.
  Future<void> beginSet() async {
    await service.start();
    for (var still = 0; still < 13; still++) {
      await see(100);
    }
    expect(service.snapshot.phase, FaceTrackingPhase.ready);
    service.beginCounting();
  }

  test('counts a rep with how deep it went and how long it took', () async {
    await beginSet();
    await see(150);
    await see(190);
    expect(service.snapshot.isDown, isTrue);
    await see(100);

    expect(service.snapshot.marks, [
      RepMark.measured(depth: 90, time: const Duration(milliseconds: 1800)),
    ]);
    expect(service.snapshot.isDown, isFalse);
  });

  test('pausing holds, even with a frame half way through', () async {
    await beginSet();
    final reading = Completer<List<Face>>();
    when(
      () => detector.processImage(any()),
    ).thenAnswer((_) => reading.future);
    onFrame(frame);

    service.pause();
    reading.complete(faceOf(100));
    await pumpEventQueue();
    expect(service.snapshot.isPaused, isTrue);

    // Getting up for water looks a lot like a push-up.
    await see(190);
    await see(100);
    expect(service.snapshot.reps, 0);

    service.resume();
    await see(190);
    await see(100);
    expect(service.snapshot.reps, 1);
  });

  test('a frame that comes back after the camera closed is ignored', () async {
    await beginSet();
    final reading = Completer<List<Face>>();
    when(
      () => detector.processImage(any()),
    ).thenAnswer((_) => reading.future);
    onFrame(frame);
    final before = await service.stop();

    reading.complete(faceOf(190));
    await pumpEventQueue();
    expect(service.snapshot, before);
  });

  test('reps added by hand stay when the camera carries on', () async {
    await beginSet();
    service.addManualReps(2);
    await see(190);
    await see(100);
    expect(service.snapshot.reps, 3);
    service.dropLastRep();
    expect(service.snapshot.marks, [RepMark.byHand, RepMark.byHand]);
  });

  test('says which it is: no permission, or no camera', () async {
    when(camera.initialize).thenThrow(
      CameraException('CameraAccessDenied', 'No'),
    );
    expect((await service.start()).phase, FaceTrackingPhase.permissionDenied);

    final without = FaceTrackingService(cameras: () async => const []);
    addTearDown(without.dispose);
    expect((await without.start()).phase, FaceTrackingPhase.unavailable);
  });
}
