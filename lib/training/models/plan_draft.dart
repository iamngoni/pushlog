//
//  pushlog
//  plan_draft.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/training/models/training_plan.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';

part 'plan_draft.freezed.dart';

/// A plan while it is being set up. Nothing in it is saved yet.
@freezed
abstract class PlanDraft with _$PlanDraft {
  const factory PlanDraft({
    /// Full push-ups in a row.
    @Default(10) int fullBest,

    /// Push-ups in a row from the knees. Kept apart from [fullBest], so
    /// looking at one never loses the other.
    @Default(6) int kneesBest,
    @Default(false) bool isOnKnees,

    /// The camera counted the best. Otherwise it is a guess.
    @Default(false) bool isMeasured,
    @Default(PlanDraft.usualDays) List<int> weekdays,
    @Default(true) bool remindersEnabled,
    @Default(7) int reminderHour,
    @Default(0) int reminderMinute,
    @Default(TrainingGoal.increaseMaximum) TrainingGoal goal,

    /// Null until someone picks a target of their own.
    int? chosenTarget,
    @Default(12) int weeks,
  }) = _PlanDraft;

  const PlanDraft._();

  /// Starts from the plan that is about to be replaced.
  factory PlanDraft.replacing(
    TrainingPlan plan, {
    required WorkoutPreferences preferences,
    required List<WorkoutSession> sessions,
    required DateTime on,
  }) {
    final profile = plan.profile;
    final best = bestLately(plan, sessions: sessions, on: on);
    return PlanDraft(
      fullBest: profile.isOnKnees ? 1 : best,
      kneesBest: profile.isOnKnees ? best : 6,
      isOnKnees: profile.isOnKnees,
      weekdays: profile.preferredWeekdays,
      remindersEnabled: preferences.remindersEnabled,
      reminderHour: preferences.reminderHour,
      reminderMinute: preferences.reminderMinute,
      goal: profile.goal == TrainingGoal.custom
          ? TrainingGoal.increaseMaximum
          : profile.goal,
      weeks: lengths.contains(profile.durationWeeks)
          ? profile.durationWeeks
          : 12,
    );
  }

  static const List<int> usualDays = [
    DateTime.monday,
    DateTime.wednesday,
    DateTime.friday,
  ];

  /// Weeks a plan can run for.
  static const List<int> lengths = [8, 12, 16];

  static const int fewestDays = 2;
  static const int mostDays = 5;

  /// Anyone who manages fewer than this starts with two sets, not three.
  static const int startsWithThreeSets = 6;

  /// The most push-ups someone has managed in a row in the last eight weeks.
  ///
  /// Only a retest or a set the camera counted says that. Reps added by hand
  /// may have been several sets.
  static int bestLately(
    TrainingPlan plan, {
    required List<WorkoutSession> sessions,
    required DateTime on,
  }) {
    final since = addDays(on, -56);
    final counted = [
      for (final test in plan.tests)
        if (!test.date.isBefore(since)) test.reps,
      for (final session in sessions)
        if (session.source == WorkoutSource.live &&
            !session.date.isBefore(since))
          session.reps,
    ];
    if (counted.isEmpty) return plan.profile.baselineMaxReps;
    return math.max(1, counted.reduce(math.max));
  }

  /// Where [weeks] weeks from [best] could reasonably end.
  ///
  /// Sets ask for about half of a best, so two more a week in the best is
  /// one more rep in every set. That is the most this suggests. Someone
  /// starting from less is offered less.
  static int suggestedTarget({required int best, required int weeks}) {
    final perWeek = (best * 0.92 / 11).clamp(0.5, 2.0);
    return best + math.max(1, (perWeek * (weeks - 1)).round());
  }

  int get best => isOnKnees ? kneesBest : fullBest;

  int get target {
    if (goal == TrainingGoal.maintainAbility) return best;
    final chosen = chosenTarget;
    return chosen != null && chosen > best
        ? chosen
        : suggestedTarget(best: best, weeks: weeks);
  }

  bool get hasEnoughDays =>
      weekdays.length >= fewestDays && weekdays.length <= mostDays;

  PlanDraft withBest(int reps, {bool isMeasured = false}) => isOnKnees
      ? copyWith(kneesBest: reps, isMeasured: isMeasured)
      : copyWith(fullBest: reps, isMeasured: isMeasured);

  /// Switches between push-ups from the knees and full ones.
  PlanDraft switched() => copyWith(isOnKnees: !isOnKnees, isMeasured: false);

  PlanDraft withDay(int weekday) => copyWith(
    weekdays: weekdays.contains(weekday)
        ? [
            for (final day in weekdays)
              if (day != weekday) day,
          ]
        : ([...weekdays, weekday]..sort()),
  );

  TrainingProfile toProfile() => TrainingProfile(
    goal: goal,
    experience: best < startsWithThreeSets
        ? TrainingExperience.newToTraining
        : TrainingExperience.regular,
    baselineSource: isMeasured
        ? BaselineSource.guidedAssessment
        : isOnKnees
        ? BaselineSource.conservativeStart
        : BaselineSource.recentResult,
    baselineMaxReps: best,
    targetMaxReps: target,
    durationWeeks: weeks,
    sessionsPerWeek: weekdays.length,
    preferredWeekdays: weekdays,
    consistencyPreference: ConsistencyPreference.weeklyPlan,
    coachingStyle: CoachingStyle.calm,
    isOnKnees: isOnKnees,
  );

  TrainingPlan toPlan(DateTime now) => TrainingPlan(
    profile: toProfile(),
    startDate: dateOnly(now),
    createdAt: now,
  );
}
