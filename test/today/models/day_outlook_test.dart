//
//  pushlog
//  day_outlook_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/today/models/day_outlook.dart';
import 'package:pushlog/today/models/day_stage.dart';
import 'package:pushlog/training/models/training_plan.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

import '../../support/generators.dart';

void main() {
  WorkoutLoaded state(TrainingPlan? plan, List<WorkoutSession> sessions) {
    final totals = <String, int>{};
    for (final session in sessions) {
      totals.update(
        dayKeyOf(session.date),
        (reps) => reps + session.reps,
        ifAbsent: () => session.reps,
      );
    }
    return WorkoutLoaded(
      dayTotals: totals,
      sessions: sessions,
      preferences: WorkoutPreferences(trainingPlan: plan),
    );
  }

  test('without a plan every day is free', () {
    final day = DateTime(2026, 12, 23);
    final outlook = DayOutlook.of(state(null, const []), day);
    expect(outlook.stage, DayStage.rest);
    expect(outlook.target, 0);
    expect(outlook.isTestDue, isFalse);
  });

  Glados3(any.testedPlan, any.intInRange(0, 130), any.intInRange(0, 120)).test(
    'knows how far along the day is, whatever the plan',
    (plan, dayInPlan, reps) {
      final day = addDays(plan.startDate, dayInPlan);
      final outlook = DayOutlook.of(
        state(plan, [
          if (reps > 0)
            WorkoutSession(
              id: 'today',
              date: day.add(const Duration(hours: 7)),
              reps: reps,
              source: WorkoutSource.manual,
            ),
        ]),
        day,
      );
      expect(outlook.reps, reps);
      switch (outlook.stage) {
        case DayStage.planFinished:
          expect(plan.isFinished(day), isTrue);
        case DayStage.rest:
          expect(plan.isTrainingDay(day), isFalse);
          expect(outlook.lanes, isEmpty);
          expect(outlook.target, 0);
        case DayStage.training:
          expect(plan.isTrainingDay(day), isTrue);
          expect(outlook.left, greaterThan(0));
          expect(outlook.current, isNotNull);
          expect(outlook.reps + outlook.left, outlook.target);
          expect(outlook.extras, isEmpty);
        case DayStage.done:
          expect(outlook.left, 0);
          expect(outlook.current, isNull);
          expect(outlook.extras, hasLength(reps - outlook.target));
      }
    },
  );

  Glados2(
    any.testedPlan,
    any.listWithLengthInRange(1, 8, any.intInRange(0, 1020)),
  ).test(
    'the stretch runs from the first rep to the last one asked for',
    (plan, minutes) {
      final day = [
        for (var ahead = 0; ahead < 7; ahead++) addDays(plan.startDate, ahead),
      ].firstWhere(plan.isTrainingDay);
      final target = plan.sessionFor(day).totalReps;
      final each = (target / minutes.length).ceil();
      final times = [
        for (final minute in minutes)
          DateTime(day.year, day.month, day.day, 6, minute),
      ]..sort();
      final stretch = DayOutlook.of(
        state(plan, [
          for (final (index, time) in times.indexed)
            WorkoutSession(
              id: '$index',
              date: time,
              reps: each,
              source: WorkoutSource.manual,
              duration: const Duration(seconds: 40),
            ),
        ]),
        day,
      ).stretch!;
      expect(stretch.began, times.first.subtract(const Duration(seconds: 40)));
      expect(stretch.ended, times[(target / each).ceil() - 1]);
    },
  );

  Glados2(any.testedPlan, any.intInRange(0, 1020)).test(
    'reps typed in all at once took no time, and too few have no end',
    (plan, minute) {
      final day = [
        for (var ahead = 0; ahead < 7; ahead++) addDays(plan.startDate, ahead),
      ].firstWhere(plan.isTrainingDay);
      final target = plan.sessionFor(day).totalReps;
      for (final reps in [target, target - 1]) {
        final outlook = DayOutlook.of(
          state(plan, [
            WorkoutSession(
              id: 'typed',
              date: DateTime(day.year, day.month, day.day, 6, minute),
              reps: reps,
              source: WorkoutSource.manual,
            ),
          ]),
          day,
        );
        expect(outlook.stretch, isNull);
      }
    },
  );
}
