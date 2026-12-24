//
//  pushlog
//  plan_words.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/training/models/plan_week.dart';
import 'package:pushlog/training/models/training_plan.dart';

/// How a plan is put into words.
abstract final class PlanWords {
  static String goal(TrainingGoal goal, AppLocalizations l10n) =>
      switch (goal) {
        TrainingGoal.increaseMaximum => l10n.goalMax,
        TrainingGoal.buildHabit => l10n.goalHabit,
        TrainingGoal.improveEndurance => l10n.goalEndurance,
        TrainingGoal.maintainAbility => l10n.goalMaintain,
        TrainingGoal.custom => l10n.goalCustom,
      };

  static String goalHelp(TrainingGoal goal, AppLocalizations l10n) =>
      switch (goal) {
        TrainingGoal.increaseMaximum => l10n.goalMaxHelp,
        TrainingGoal.buildHabit => l10n.goalHabitHelp,
        TrainingGoal.improveEndurance => l10n.goalEnduranceHelp,
        TrainingGoal.maintainAbility => l10n.goalMaintainHelp,
        TrainingGoal.custom => l10n.goalCustomHelp,
      };

  static const List<TrainingGoal> goals = [
    TrainingGoal.increaseMaximum,
    TrainingGoal.buildHabit,
    TrainingGoal.improveEndurance,
    TrainingGoal.maintainAbility,
    TrainingGoal.custom,
  ];

  static List<({TrainingGoal value, String label, String? detail})> goalOptions(
    AppLocalizations l10n,
  ) => [
    for (final option in goals)
      (
        value: option,
        label: goal(option, l10n),
        detail: goalHelp(option, l10n),
      ),
  ];

  static List<({int value, String label, String? detail})> lengthOptions(
    List<int> lengths,
    AppLocalizations l10n, {
    required DateTime Function(int weeks) endOf,
  }) => [
    for (final weeks in lengths)
      (
        value: weeks,
        label: l10n.planWeeks(weeks),
        detail: l10n.planEnds(formatShortDay(endOf(weeks))),
      ),
  ];

  /// `Mon, Wed and Fri`
  static String days(List<int> weekdays, AppLocalizations l10n) {
    // 5 January 2026 is a Monday.
    final names = [
      for (final weekday in [...weekdays]..sort())
        formatWeekday(DateTime(2026, 1, 4 + weekday)),
    ];
    if (names.length < 2) return names.join();
    return l10n.listAnd(
      names.sublist(0, names.length - 1).join(', '),
      names.last,
    );
  }

  static String climb(TrainingPlan plan, AppLocalizations l10n) {
    if (plan.profile.isOnKnees) return l10n.planOnKnees;
    final climb = PlanWeek.climbOf(PlanWeek.preview(plan));
    if (climb.isLevel) {
      return plan.profile.goal == TrainingGoal.maintainAbility
          ? l10n.planLevel
          : l10n.planClimbs;
    }
    return climb.isOneEachWeek ? l10n.planClimbsByOne : l10n.planClimbs;
  }

  /// Where someone began, where they should be now, and how hard a set is
  /// next to that.
  static String standing(
    TrainingPlan plan,
    AppLocalizations l10n, {
    required DateTime on,
  }) {
    final session = plan.weekAt(plan.weekIndexFor(on));
    final now = session.capacity;
    final test = plan.tests.lastOrNull;
    final from = test?.reps ?? plan.profile.baselineMaxReps;
    final start = now == from
        ? l10n.planJustStarted(from)
        : test == null
        ? l10n.planSoFar(from, now)
        : l10n.planSinceTest(from, now);
    final share = switch (session.repsPerSet / now) {
      < 0.37 => l10n.planShareEasy,
      < 0.47 => l10n.planShareUnder,
      <= 0.53 => l10n.planShareHalf,
      <= 0.7 => l10n.planShareOver,
      // One rep out of a best of one. Saying so helps nobody.
      _ => null,
    };
    return [start, ?share].join(' ');
  }

  /// `3 sets of 12`
  static String session(TrainingPlan plan, int week, AppLocalizations l10n) {
    final size = plan.weekAt(week);
    return plan.profile.isOnKnees
        ? l10n.setsOfOnKnees(size.sets, size.repsPerSet)
        : l10n.setsOf(size.sets, size.repsPerSet);
  }
}
