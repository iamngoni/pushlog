//
//  pushlog
//  day_outlook.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pushlog/today/models/day_stage.dart';
import 'package:pushlog/today/models/set_lane.dart';
import 'package:pushlog/training/models/training_plan.dart';
import 'package:pushlog/workout/models/data/day_log.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

part 'day_outlook.freezed.dart';

/// Everything Today needs to know about one day.
@freezed
abstract class DayOutlook with _$DayOutlook {
  const factory DayOutlook({
    required DateTime day,
    required DayStage stage,
    required DayLog log,
    required int reps,
    TrainingPlan? plan,

    /// What the plan asks for. Null when it asks for nothing.
    PlannedSession? session,
    @Default(<SetLane>[]) List<SetLane> lanes,

    /// Reps done after every planned set was full.
    @Default(<RepMark>[]) List<RepMark> extras,
  }) = _DayOutlook;

  const DayOutlook._();

  factory DayOutlook.of(WorkoutLoaded state, DateTime day) {
    final plan = state.preferences.trainingPlan;
    final log = state.logOn(day);
    final reps = state.countOn(day);
    if (plan == null || plan.isFinished(day)) {
      return DayOutlook(
        day: day,
        stage: plan == null ? DayStage.rest : DayStage.planFinished,
        log: log,
        reps: reps,
        plan: plan,
      );
    }

    final session = plan.sessionFor(day);
    if (!session.isTrainingDay) {
      return DayOutlook(
        day: day,
        stage: DayStage.rest,
        log: log,
        reps: reps,
        plan: plan,
      );
    }
    final sets = session.sets;
    final repsPerSet = session.repsPerSet;
    return DayOutlook(
      day: day,
      stage: reps >= session.totalReps ? DayStage.done : DayStage.training,
      log: log,
      reps: reps,
      plan: plan,
      session: session,
      lanes: SetLane.pour(log, sets: sets, repsPerSet: repsPerSet),
      extras: SetLane.extras(log, sets: sets, repsPerSet: repsPerSet),
    );
  }

  int get target => session?.totalReps ?? 0;

  int get left => target > reps ? target - reps : 0;

  /// The set being worked on, or null once they are all full.
  SetLane? get current => lanes.where((lane) => !lane.isDone).firstOrNull;

  bool get isTestDue => plan?.isTestDue(day) ?? false;

  /// From the first rep of the day to the last one the plan asked for. Null
  /// until that is in, and when it was all typed in at once, which leaves no
  /// time to speak of.
  ({DateTime began, DateTime ended})? get stretch {
    final ended = lanes.lastOrNull?.finishedAt;
    if (log.sessions.isEmpty || ended == null) return null;
    final first = log.sessions.first;
    final began = first.date.subtract(first.duration ?? Duration.zero);
    if (ended.difference(began).inSeconds < 30) return null;
    return (began: began, ended: ended);
  }
}
