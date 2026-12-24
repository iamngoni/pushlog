//
//  pushlog
//  plan_week.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/training/models/training_plan.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

part 'plan_week.freezed.dart';

/// One week of a plan: what it asks for, and what came of it.
@freezed
abstract class PlanWeek with _$PlanWeek {
  const factory PlanWeek({
    /// Counted from 1, the way people say it.
    required int number,
    required int sets,
    required int repsPerSet,

    /// Ends with a retest.
    required bool isTest,
    @Default(false) bool isNow,

    /// Reps from one day of the week, up to what a session asks for: today
    /// while it is a training day, and otherwise the fullest day. Empty for
    /// a week nobody has trained in.
    @Default(<RepMark>[]) List<RepMark> done,

    /// Whether each planned session was done, in order. Empty for a week
    /// that has not started.
    @Default(<bool>[]) List<bool> sessions,
  }) = _PlanWeek;

  const PlanWeek._();

  factory PlanWeek.planned(TrainingPlan plan, int index) {
    final week = plan.weekAt(index);
    return PlanWeek(
      number: index + 1,
      sets: week.sets,
      repsPerSet: week.repsPerSet,
      isTest: plan.isTestWeek(index),
    );
  }

  /// What each week asks for, before any of it has happened.
  static List<PlanWeek> preview(TrainingPlan plan) => [
    for (var week = 0; week < plan.profile.durationWeeks; week++)
      PlanWeek.planned(plan, week),
  ];

  static List<PlanWeek> of(
    WorkoutLoaded state,
    TrainingPlan plan, {
    required DateTime today,
  }) {
    final now = plan.isFinished(today) ? null : plan.weekIndexFor(today);
    return [
      for (final (index, week) in preview(plan).indexed)
        if (daysBetween(plan.startOfWeek(index), today) < 0)
          week
        else
          week.copyWith(
            isNow: index == now,
            done: _done(state, plan, index, today: today),
            sessions: _sessions(state, plan, index),
          ),
    ];
  }

  static List<DateTime> _days(TrainingPlan plan, int index) {
    final start = plan.startOfWeek(index);
    return [
      for (var day = 0; day < DateTime.daysPerWeek; day++) addDays(start, day),
    ];
  }

  static List<RepMark> _done(
    WorkoutLoaded state,
    TrainingPlan plan,
    int index, {
    required DateTime today,
  }) {
    final week = plan.weekAt(index);
    final days = _days(plan, index);
    final isTraining =
        plan.isTrainingDay(today) && days.any((day) => isSameDay(day, today));
    final day = isTraining
        ? today
        : days.reduce(
            (a, b) => state.countOn(b) > state.countOn(a) ? b : a,
          );
    return state.marksOn(day).take(week.sets * week.repsPerSet).toList();
  }

  /// A session done on another day stands in for the first one missed, the
  /// same way Today counts them.
  static List<bool> _sessions(
    WorkoutLoaded state,
    TrainingPlan plan,
    int index,
  ) {
    final planned = <bool>[];
    var moved = 0;
    for (final day in _days(plan, index)) {
      final isDone = state.isSessionDone(day);
      if (plan.isTrainingDay(day)) {
        planned.add(isDone);
      } else if (isDone) {
        moved++;
      }
    }
    return [
      for (final isDone in planned)
        if (isDone) true else moved-- > 0,
    ];
  }

  int get total => sets * repsPerSet;

  bool get hasStarted => sessions.isNotEmpty;

  int get sessionsDone => sessions.where((isDone) => isDone).length;

  /// A place for every rep the session asks for, filled as far as it went.
  List<RepMark> get marks => [
    ...done,
    for (var rep = done.length; rep < total; rep++) RepMark.toGo,
  ];

  /// How the sets grow from the first week to the last.
  static ({bool isLevel, bool isOneEachWeek}) climbOf(List<PlanWeek> weeks) {
    final steps = [
      for (var week = 1; week < weeks.length; week++)
        weeks[week].repsPerSet - weeks[week - 1].repsPerSet,
    ];
    return (
      isLevel: steps.every((step) => step == 0),
      isOneEachWeek: steps.isNotEmpty && steps.every((step) => step == 1),
    );
  }

  static int longest(List<PlanWeek> weeks) =>
      weeks.fold(0, (most, week) => math.max(most, week.total));
}
