//
//  pushlog
//  counting_state.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

part of 'counting_bloc.dart';

@freezed
abstract class CountingState with _$CountingState {
  const factory CountingState({
    @Default(CountingStep.opening) CountingStep step,

    /// False when the person counts, by tapping the screen.
    @Default(true) bool isByCamera,
    CameraProblem? problem,

    // Getting into position.

    /// Whether the phone is lying on its back. Null on a phone that cannot
    /// tell.
    bool? isFlat,
    @Default(false) bool hasFace,
    @Default(false) bool isTooClose,

    /// How far round the ring has closed, 0 to 1.
    @Default(0.0) double hold,

    // Counting.
    @Default(<RepMark>[]) List<RepMark> marks,

    /// How large the face is against its size at the top of a rep.
    @Default(1.0) double closeness,

    /// Deep enough. The rep counts once they are back at the top.
    @Default(false) bool isDown,

    /// The last thing that happened was a rep too shallow to count.
    @Default(false) bool wasTooShallow,

    /// Nobody has been in front of the camera for a few seconds.
    @Default(false) bool isFaceLost,
    @Default(false) bool isPaused,
    @Default(Duration.zero) Duration elapsed,
    int? heartRate,
    double? calories,

    // Checking the set.
    int? effort,
    DateTime? endedAt,

    /// Done was pressed on the watch. It means the same as Save here.
    @Default(false) bool isSaveAsked,
    @Default(false) bool isSaving,
    @Default(false) bool isHealthExportFailed,

    /// The health app took the set, from the watch or from the phone.
    @Default(false) bool isInHealth,
    String? sessionId,
  }) = _CountingState;

  const CountingState._();

  int get reps => marks.length;

  int get repsByHand => marks.where((mark) => mark == RepMark.byHand).length;

  /// Mean time for each rep. Null before the first.
  Duration? get timePerRep => reps == 0 ? null : elapsed ~/ reps;

  int? get deepest => _depths.isEmpty ? null : _depths.reduce(math.max);

  /// Depth of the last rep the camera measured.
  int? get lastDepth => _depths.lastOrNull;

  List<int> get _depths => [
    for (final mark in marks)
      if (mark.isMeasured) mark.depth!,
  ];

  /// Leaving now would lose something that cannot be done over.
  bool get hasUnsavedReps =>
      reps > 0 &&
      (step == CountingStep.counting || step == CountingStep.review);
}
