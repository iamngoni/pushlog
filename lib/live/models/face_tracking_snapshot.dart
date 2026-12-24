//
//  pushlog
//  face_tracking_snapshot.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pushlog/live/models/face_rep_counter.dart';
import 'package:pushlog/live/models/face_tracking_phase.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

export 'package:pushlog/live/models/face_tracking_phase.dart';

part 'face_tracking_snapshot.freezed.dart';

/// What the camera knows after its latest frame.
@freezed
abstract class FaceTrackingSnapshot with _$FaceTrackingSnapshot {
  const factory FaceTrackingSnapshot({
    @Default(FaceTrackingPhase.idle) FaceTrackingPhase phase,

    /// Every rep so far, with how deep it went and how long it took.
    @Default(<RepMark>[]) List<RepMark> marks,
    @Default(FaceRepIssue.none) FaceRepIssue issue,

    /// How close the face is, as a multiple of its size at the top of a rep.
    /// Null before the top has been measured.
    double? closeness,

    /// Deep enough to count, once the person is back at the top.
    @Default(false) bool isDown,

    /// This frame came back up from a rep too shallow to count.
    @Default(false) bool isMissedRep,
  }) = _FaceTrackingSnapshot;

  const FaceTrackingSnapshot._();

  int get reps => marks.length;

  bool get isRunning => switch (phase) {
    FaceTrackingPhase.searching ||
    FaceTrackingPhase.calibrating ||
    FaceTrackingPhase.ready ||
    FaceTrackingPhase.counting ||
    FaceTrackingPhase.paused => true,
    _ => false,
  };

  bool get isPaused => phase == FaceTrackingPhase.paused;

  bool get isUsable =>
      phase != FaceTrackingPhase.unavailable &&
      phase != FaceTrackingPhase.permissionDenied;

  /// Whether the top has been measured, so a session can start counting.
  bool get isReadyToCount =>
      phase == FaceTrackingPhase.ready ||
      phase == FaceTrackingPhase.counting ||
      phase == FaceTrackingPhase.paused;

  bool get hasFace =>
      issue != FaceRepIssue.notVisible && phase != FaceTrackingPhase.searching;
}
