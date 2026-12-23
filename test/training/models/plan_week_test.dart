//
//  pushlog
//  plan_week_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/training/models/plan_draft.dart';
import 'package:pushlog/training/models/plan_week.dart';
import 'package:pushlog/training/models/training_plan.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

import '../../support/generators.dart';

void main() {
  WorkoutLoaded trained(TrainingPlan plan, Map<DateTime, int> reps) =>
      WorkoutLoaded(
        dayTotals: {
          for (final MapEntry(:key, :value) in reps.entries)
            dayKeyOf(key): value,
        },
        sessions: [
          for (final MapEntry(:key, :value) in reps.entries)
            WorkoutSession(
              id: dayKeyOf(key),
              date: key,
              reps: value,
              source: WorkoutSource.manual,
            ),
        ],
        preferences: WorkoutPreferences(trainingPlan: plan),
      );

  test('training on Tuesday stands in for a Monday that was missed', () {
    // Three days a week, from a Monday three weeks ago.
    final start = addDays(mondayOf(DateTime.now()), -21);
    final plan = const PlanDraft(fullBest: 24).toPlan(start);
    final weeks = PlanWeek.of(
      trained(plan, {
        addDays(start, 1): 36,
        addDays(start, 2): 36,
        // Nothing on Friday.
      }),
      plan,
      today: DateTime.now(),
    );
    expect(weeks.first.sessions, [true, true, false]);
    expect(weeks.first.sessionsDone, 2);
    expect(weeks[1].sessions, [false, false, false]);
  });

  test('knows when every week adds one rep', () {
    final plan = const PlanDraft(fullBest: 24).toPlan(DateTime(2026, 12, 7));
    final weeks = PlanWeek.preview(plan);
    expect(PlanWeek.climbOf(weeks).isOneEachWeek, isTrue);
    expect(weeks.first.total, 36);
    expect(PlanWeek.longest(weeks), weeks.last.total);
    expect(
      [
        for (final week in weeks)
          if (week.isTest) week.number,
      ],
      [4, 8, 12],
    );
  });

  Glados3(
    any.testedPlan,
    any.intInRange(0, 130),
    any.listWithLengthInRange(0, 40, any.intInRange(0, 80)),
  ).test('a week never claims more than it asked for', (
    plan,
    dayInPlan,
    reps,
  ) {
    final today = addDays(plan.startDate, dayInPlan);
    final weeks = PlanWeek.of(
      trained(plan, {
        for (final (index, count) in reps.indexed)
          if (count > 0) addDays(plan.startDate, index * 3): count,
      }),
      plan,
      today: today,
    );
    expect(weeks, hasLength(plan.profile.durationWeeks));
    expect(
      weeks.where((week) => week.isNow),
      hasLength(plan.isFinished(today) ? 0 : 1),
    );
    for (final (index, week) in weeks.indexed) {
      expect(week.number, index + 1);
      expect(week.marks, hasLength(week.total));
      expect(week.sessionsDone, lessThanOrEqualTo(week.sessions.length));
      final isAhead = daysBetween(today, plan.startOfWeek(index)) > 0;
      expect(week.hasStarted, !isAhead);
      if (isAhead) expect(week.done, isEmpty);
    }
  });
}
