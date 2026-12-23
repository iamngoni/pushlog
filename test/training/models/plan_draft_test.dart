//
//  pushlog
//  plan_draft_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/training/models/best_test.dart';
import 'package:pushlog/training/models/plan_draft.dart';
import 'package:pushlog/training/models/training_plan.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';

import '../../support/generators.dart';

void main() {
  final today = DateTime(2026, 12, 23);

  test('a best of 24 climbs to 46 in twelve weeks', () {
    expect(PlanDraft.suggestedTarget(best: 24, weeks: 12), 46);
  });

  test('a target of their own only counts above their best', () {
    const draft = PlanDraft(fullBest: 20, chosenTarget: 60);
    expect(draft.target, 60);
    expect(draft.copyWith(fullBest: 70).target, greaterThan(70));
    expect(
      draft.copyWith(goal: TrainingGoal.maintainAbility).target,
      draft.best,
    );
  });

  test('knees and full push-ups keep separate numbers', () {
    final draft = const PlanDraft(fullBest: 12).switched().withBest(8);
    expect(draft.best, 8);
    expect(draft.switched().best, 12);
  });

  test('only a counted set or a retest says what someone can do', () {
    WorkoutSession session(int reps, WorkoutSource source, int daysAgo) =>
        WorkoutSession(
          id: '$reps',
          date: DateTime(2026, 12, 23 - daysAgo),
          reps: reps,
          source: source,
        );
    final plan = const PlanDraft().toPlan(DateTime(2026, 9));
    int best(List<WorkoutSession> sessions, [TrainingPlan? other]) =>
        PlanDraft.bestLately(other ?? plan, sessions: sessions, on: today);

    expect(best(const []), 10);
    // Fifty by hand may have been five tens.
    expect(best([session(50, WorkoutSource.manual, 1)]), 10);
    expect(best([session(22, WorkoutSource.live, 1)]), 22);
    expect(best([session(40, WorkoutSource.live, 90)]), 10);
    expect(
      best(
        [session(22, WorkoutSource.live, 1)],
        plan.withTest(BestTest(date: DateTime(2026, 12, 20), reps: 31)),
      ),
      31,
    );
  });

  test('a new plan starts from where the last one got to', () {
    final old = const PlanDraft(
      weekdays: [2, 4],
      goal: TrainingGoal.improveEndurance,
      weeks: 8,
    ).toPlan(DateTime(2026, 10));
    final next = PlanDraft.replacing(
      old,
      preferences: const WorkoutPreferences(reminderHour: 18),
      sessions: [
        WorkoutSession(
          id: 'recent',
          date: DateTime(2026, 12, 20),
          reps: 26,
          source: WorkoutSource.live,
        ),
      ],
      on: today,
    );
    expect(next.best, 26);
    expect(next.weekdays, [2, 4]);
    expect(next.goal, TrainingGoal.improveEndurance);
    expect(next.weeks, 8);
    expect(next.reminderHour, 18);
  });

  Glados2(any.intInRange(1, 400), any.choose(PlanDraft.lengths)).test(
    'a suggested target is always further, and never too far',
    (best, weeks) {
      final target = PlanDraft.suggestedTarget(best: best, weeks: weeks);
      expect(target, greaterThan(best));
      expect(target, lessThanOrEqualTo(best + 2 * (weeks - 1)));
      expect(
        PlanDraft.suggestedTarget(best: best, weeks: weeks + 4),
        greaterThanOrEqualTo(target),
      );
    },
  );

  Glados2(any.draft, any.intInRange(1, 8)).test(
    'pressing a day twice changes nothing',
    (draft, day) {
      expect(draft.withDay(day).withDay(day), draft);
      expect(
        (draft.withDay(day).weekdays.length - draft.weekdays.length).abs(),
        1,
      );
    },
  );

  Glados2(any.draft, any.moment).test(
    'every plan that can be set up can be trained',
    (draft, now) {
      expect(draft.hasEnoughDays, isTrue);
      final plan = draft.toPlan(now);
      expect(TrainingPlan.fromJson(plan.toJson()), plan);
      expect(plan.capacityForWeek(0), draft.best);
      expect(plan.capacityForWeek(draft.weeks - 1), draft.target);
      expect(plan.sessionFor(now).sets, inInclusiveRange(2, 3));
      expect(
        plan.sessionAfter(plan.startDate.subtract(const Duration(days: 1))),
        isNotNull,
      );
    },
  );
}
