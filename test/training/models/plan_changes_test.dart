//
//  pushlog
//  plan_changes_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/training/models/best_test.dart';
import 'package:pushlog/training/models/plan_changes.dart';
import 'package:pushlog/training/models/plan_draft.dart';
import 'package:pushlog/training/models/training_plan.dart';

import '../../support/generators.dart';

typedef Change = TrainingPlan Function(TrainingPlan plan, DateTime on);

void main() {
  final start = DateTime(2026, 12, 7);
  final weekThree = DateTime(2026, 12, 23);
  final plan = const PlanDraft(fullBest: 24).toPlan(start);

  test('a new target leaves the weeks behind as they were', () {
    final changed = plan.withTarget(80, on: weekThree);
    expect(changed.weekAt(0), plan.weekAt(0));
    expect(changed.weekAt(1), plan.weekAt(1));
    expect(changed.capacityForWeek(11), 80);
    expect(
      changed.weekAt(11).repsPerSet,
      greaterThan(plan.weekAt(11).repsPerSet),
    );
  });

  test('moving a session to another day asks for the same reps', () {
    final moved = plan.withDays(const [6, 2, 4], on: weekThree);
    expect(moved.profile.preferredWeekdays, [2, 4, 6]);
    expect(moved.settledWeeks, isEmpty);
    for (var week = 0; week < 12; week++) {
      expect(moved.weekAt(week), plan.weekAt(week));
    }
  });

  test('days changed twice in a week remember what was trained on', () {
    final once = plan.withDays(const [1, 2, 3, 4, 5], on: weekThree);
    final twice = once.withDays(const [6, 7], on: weekThree);
    // Weeks run from Monday the 7th. The third began on the 21st.
    for (final changed in [once, twice]) {
      expect(changed.weekdaysOn(DateTime(2026, 12, 20)), const [1, 3, 5]);
      expect(changed.earlierDays, hasLength(1));
    }
    expect(twice.weekdaysOn(DateTime(2026, 12, 21)), const [6, 7]);
    final later = twice.withDays(const [2, 4], on: DateTime(2027, 1, 6));
    expect(later.weekdaysOn(DateTime(2026, 12, 20)), const [1, 3, 5]);
    expect(later.weekdaysOn(DateTime(2027, 1, 3)), const [6, 7]);
    expect(later.weekdaysOn(DateTime(2027, 1, 4)), const [2, 4]);
  });

  test('aiming higher stops being "keep what I have"', () {
    final holding = plan.withGoal(TrainingGoal.maintainAbility, on: weekThree);
    expect(holding.profile.targetMaxReps, plan.capacityForWeek(2));
    expect(
      holding.withTarget(60, on: weekThree).profile.goal,
      TrainingGoal.custom,
    );
  });

  test('a retest starts the climb again from the new best', () {
    final day = DateTime(2027);
    final tested = plan.withTest(BestTest(date: day, reps: 40));
    expect(plan.isTestDue(day), isTrue);
    expect(tested.isTestDue(day), isFalse);
    expect(tested.weekAt(3), plan.weekAt(3));
    expect(tested.capacityForWeek(4), greaterThanOrEqualTo(40));
    expect(tested.capacityForWeek(11), 46);
    // Better than the target already, so there is nothing to climb down to.
    final past = plan.withTest(BestTest(date: day, reps: 60));
    expect(past.capacityForWeek(11), 60);
  });

  final change = any.combine4<int, List<int>, int, int, Change>(
    any.intInRange(0, 5),
    any.weekdays,
    any.intInRange(1, 200),
    any.choose(PlanDraft.lengths),
    (kind, days, target, weeks) =>
        (plan, on) => switch (kind) {
          0 => plan.withDays(days, on: on),
          1 => plan.withTarget(target, on: on),
          2 => plan.withGoal(TrainingGoal.maintainAbility, on: on),
          3 => plan.withGoal(TrainingGoal.improveEndurance, on: on),
          _ when plan.lengthsLeft(on).contains(weeks) => plan.withLength(
            weeks,
            on: on,
          ),
          _ => plan,
        },
  );

  Glados3(any.testedPlan, any.intInRange(0, 111), any.list(change)).test(
    'no change ever rewrites a week that is over',
    (plan, dayInPlan, changes) {
      // Nobody changes a plan before a retest they have already done.
      final since = plan.tests.isEmpty ? plan.startDate : plan.tests.last.date;
      final on = addDays(since, dayInPlan);
      if (plan.isFinished(on)) return;
      final now = plan.weekIndexFor(on);
      var changed = plan;
      for (final apply in changes) {
        changed = apply(changed, on);
      }
      expect(changed.weekIndexFor(on), now);
      for (var week = 0; week < now; week++) {
        expect(changed.weekAt(week), plan.weekAt(week));
      }
      for (var day = 0; day < now * DateTime.daysPerWeek; day++) {
        final date = addDays(plan.startDate, day);
        expect(changed.isTrainingDay(date), plan.isTrainingDay(date));
      }
      final ahead = changed.startOfWeek(now);
      for (var day = 0; day < DateTime.daysPerWeek; day++) {
        final date = addDays(ahead, day);
        expect(
          changed.isTrainingDay(date),
          changed.profile.preferredWeekdays.contains(date.weekday),
        );
      }
      for (var week = 0; week < changed.profile.durationWeeks; week++) {
        final asked = changed.weekAt(week);
        expect(asked.repsPerSet, greaterThanOrEqualTo(1));
        if (asked.capacity > 1) {
          expect(asked.repsPerSet, lessThan(asked.capacity));
        }
      }
      expect(TrainingPlan.fromJson(changed.toJson()), changed);
    },
  );

  Glados2(any.plan, any.intInRange(0, 130)).test(
    'every length on offer leaves a week to train',
    (plan, dayInPlan) {
      final on = addDays(plan.startDate, dayInPlan);
      final lengths = plan.lengthsLeft(on);
      expect(lengths, contains(plan.profile.durationWeeks));
      expect(lengths, [...lengths]..sort());
      for (final weeks in lengths) {
        if (weeks == plan.profile.durationWeeks) continue;
        expect(plan.withLength(weeks, on: on).isFinished(on), isFalse);
      }
    },
  );

  Glados2(any.testedPlan, any.intInRange(-10, 130)).test(
    'the next session is the first training day still to come',
    (plan, dayInPlan) {
      final day = addDays(plan.startDate, dayInPlan);
      final next = plan.sessionAfter(day);
      if (next == null) {
        for (var date = addDays(day, 1); !plan.isFinished(date);) {
          expect(plan.isTrainingDay(date), isFalse);
          date = addDays(date, 1);
        }
        return;
      }
      expect(daysBetween(day, next.date), greaterThan(0));
      expect(next.isTrainingDay, isTrue);
      expect(next.totalReps, greaterThan(0));
      for (
        var date = addDays(day, 1);
        daysBetween(date, next.date) > 0;
        date = addDays(date, 1)
      ) {
        expect(plan.isTrainingDay(date), isFalse);
      }
    },
  );
}
