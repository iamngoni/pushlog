//
//  pushlog
//  plan_changes.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/training/models/plan_draft.dart';
import 'package:pushlog/training/models/training_plan.dart';

/// What can be changed about a plan that is already running.
///
/// Each of these leaves the weeks behind as they were.
extension PlanChanges on TrainingPlan {
  TrainingPlan withDays(List<int> weekdays, {required DateTime on}) =>
      withProfile(
        profile.copyWith(
          sessionsPerWeek: weekdays.length,
          preferredWeekdays: [...weekdays]..sort(),
        ),
        on: on,
      );

  TrainingPlan withTarget(int reps, {required DateTime on}) => withProfile(
    profile.copyWith(
      targetMaxReps: reps,
      // Aiming higher is the one thing "keep what I have" is not.
      goal: profile.goal == TrainingGoal.maintainAbility
          ? TrainingGoal.custom
          : profile.goal,
    ),
    on: on,
  );

  TrainingPlan withGoal(TrainingGoal goal, {required DateTime on}) {
    final now = capacityForWeek(weekIndexFor(on));
    final int target;
    if (goal == TrainingGoal.maintainAbility) {
      target = now;
    } else if (profile.goal == TrainingGoal.maintainAbility) {
      target = PlanDraft.suggestedTarget(
        best: now,
        weeks: profile.durationWeeks - weekIndexFor(on),
      );
    } else {
      target = profile.targetMaxReps;
    }
    return withProfile(
      profile.copyWith(goal: goal, targetMaxReps: target),
      on: on,
    );
  }

  TrainingPlan withLength(int weeks, {required DateTime on}) =>
      withProfile(profile.copyWith(durationWeeks: weeks), on: on);

  /// Lengths that still leave at least one week to train.
  List<int> lengthsLeft(DateTime on) {
    // Counted from the start rather than asked of the plan, which stays on
    // its last week once it is over.
    final week = daysBetween(startDate, on) ~/ DateTime.daysPerWeek;
    return [
      for (final weeks in {...PlanDraft.lengths, profile.durationWeeks})
        if (weeks > week + 1 || weeks == profile.durationWeeks) weeks,
    ]..sort();
  }
}
