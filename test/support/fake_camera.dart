//
//  pushlog
//  fake_camera.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:camera/camera.dart' show CameraController;
import 'package:mocktail/mocktail.dart';
import 'package:pushlog/live/models/face_tracking_snapshot.dart';
import 'package:pushlog/live/services/face_tracking_service.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// A camera that sees what a test tells it to.
class FakeCamera extends Fake implements FaceTrackingService {
  final StreamController<FaceTrackingSnapshot> frames =
      StreamController.broadcast();

  /// What it finds when it is opened.
  FaceTrackingPhase opensAs = FaceTrackingPhase.searching;

  bool isOpen = false;
  int timesMeasured = 0;

  @override
  FaceTrackingSnapshot snapshot = const FaceTrackingSnapshot();

  @override
  CameraController? get cameraController => null;

  @override
  Stream<FaceTrackingSnapshot> get snapshots => frames.stream;

  FaceTrackingSnapshot see(FaceTrackingSnapshot next) {
    snapshot = next;
    frames.add(next);
    return next;
  }

  /// One more rep, back at the top.
  void doRep({int depth = 90}) => see(
    snapshot.copyWith(
      marks: [
        ...snapshot.marks,
        RepMark.measured(depth: depth),
      ],
      isDown: false,
    ),
  );

  @override
  Future<FaceTrackingSnapshot> start() async {
    isOpen = opensAs == FaceTrackingPhase.searching;
    return see(FaceTrackingSnapshot(phase: opensAs));
  }

  @override
  FaceTrackingSnapshot beginCounting() => see(
    snapshot.copyWith(phase: FaceTrackingPhase.counting, marks: const []),
  );

  @override
  FaceTrackingSnapshot recalibrate() {
    timesMeasured++;
    return see(snapshot.copyWith(phase: FaceTrackingPhase.calibrating));
  }

  @override
  FaceTrackingSnapshot pause() =>
      see(snapshot.copyWith(phase: FaceTrackingPhase.paused));

  @override
  FaceTrackingSnapshot resume() =>
      see(snapshot.copyWith(phase: FaceTrackingPhase.counting));

  @override
  FaceTrackingSnapshot addManualReps(int count) => see(
    snapshot.copyWith(
      marks: [
        ...snapshot.marks,
        for (var rep = 0; rep < count; rep++) RepMark.byHand,
      ],
    ),
  );

  @override
  void dropLastRep() => see(
    snapshot.copyWith(
      marks: snapshot.marks.sublist(0, snapshot.marks.length - 1),
    ),
  );

  @override
  Future<FaceTrackingSnapshot> stop() async {
    isOpen = false;
    return snapshot;
  }
}
