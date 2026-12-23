//
//  pushlog
//  watch_today.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/platform/watch/watch_day.dart';
import 'package:pushlog/platform/watch/watch_entry.dart';
import 'package:pushlog/training/models/training_plan.dart';
import 'package:pushlog/workout/models/data/rep_kind.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

part 'watch_today.freezed.dart';
part 'watch_today.g.dart';

/// Everything the watch needs to show today, and nothing else.
@freezed
abstract class WatchToday with _$WatchToday {
  const factory WatchToday({
    required String owner,

    /// `2026-08-28`
    required String day,
    required int reps,

    /// One number for each rep. See [levelOf].
    @Default(<int>[]) List<int> marks,

    /// Both 0 when the plan asks for nothing today.
    @Default(0) int sets,
    @Default(0) int repsPerSet,
    @Default(<WatchDay>[]) List<WatchDay> ahead,

    /// Reps from the watch that have arrived, or that arrived and were then
    /// deleted. It can stop holding on to these.
    @Default(<String>[]) List<String> kept,
  }) = _WatchToday;

  const WatchToday._();

  factory WatchToday.fromJson(Map<String, dynamic> json) =>
      _$WatchTodayFromJson(json);

  factory WatchToday.of(
    WorkoutLoaded state,
    DateTime now, {
    required String owner,
  }) {
    final day = dateOnly(now);
    final plan = state.preferences.trainingPlan;
    final session = plan?.sessionFor(day);
    final isPlanned =
        session != null && session.isTrainingDay && !plan!.isFinished(day);
    return WatchToday(
      owner: owner,
      day: dayKeyOf(day),
      reps: state.countOn(day),
      marks: [
        for (final mark in state.marksOn(day).take(mostMarks)) levelOf(mark),
      ],
      sets: isPlanned ? session.sets : 0,
      repsPerSet: isPlanned ? session.repsPerSet : 0,
      ahead: _sessionsAfter(day, plan),
      kept: [
        ...state.sessions
            .map((session) => session.id)
            .where(WatchEntry.isFromWatch)
            .take(mostKept),
        ...state.deletedSessionIds.where(WatchEntry.isFromWatch).take(mostKept),
      ],
    );
  }

  /// More reps than the watch has room to draw.
  static const int mostMarks = 400;

  /// Weeks of entries, and small enough to send every time something
  /// changes.
  static const int mostKept = 60;

  static const int daysAhead = 10;

  /// A rep in one number: its depth, 1 when the camera saw it but did not
  /// save how deep, and 0 when it was added by hand.
  static int levelOf(RepMark mark) => switch (mark.kind) {
    RepKind.measured => mark.depth ?? 1,
    RepKind.counted => 1,
    RepKind.byHand || RepKind.toGo => 0,
  };

  static List<WatchDay> _sessionsAfter(DateTime day, TrainingPlan? plan) {
    final sessions = <WatchDay>[];
    var next = plan?.sessionAfter(day);
    while (next != null && sessions.length < daysAhead) {
      sessions.add(
        WatchDay(
          day: dayKeyOf(next.date),
          sets: next.sets,
          repsPerSet: next.repsPerSet,
        ),
      );
      next = plan?.sessionAfter(next.date);
    }
    return sessions;
  }
}
