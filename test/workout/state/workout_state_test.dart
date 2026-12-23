import 'package:glados/glados.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/training/models/plan_draft.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

import '../../support/generators.dart';

void main() {
  WorkoutLoaded state({
    Map<String, int>? dayTotals,
    List<WorkoutSession> sessions = const [],
    WorkoutPreferences preferences = const WorkoutPreferences(),
  }) {
    final totals = <String, int>{};
    for (final session in sessions) {
      totals.update(
        dayKeyOf(session.date),
        (reps) => reps + session.reps,
        ifAbsent: () => session.reps,
      );
    }
    return WorkoutLoaded(
      dayTotals: {...totals, ...?dayTotals},
      sessions: sessions,
      preferences: preferences,
    );
  }

  test('week count includes Monday through today only', () {
    final today = DateTime.now();
    final monday = mondayOf(today);
    final totals = <String, int>{};
    var expected = 0;
    for (var offset = 0; offset < today.weekday; offset++) {
      totals[dayKeyOf(addDays(monday, offset))] = offset + 1;
      expected += offset + 1;
    }
    totals[dayKeyOf(addDays(monday, -1))] = 99;
    totals[dayKeyOf(addDays(monday, 7))] = 99;

    expect(state(dayTotals: totals).weekCount, expected);
  });

  test('a run of days is not over until today is', () {
    final today = dateOnly(DateTime.now());
    final yesterday = state(
      dayTotals: {
        for (var back = 1; back <= 3; back++)
          dayKeyOf(addDays(today, -back)): 10,
      },
    );
    expect(yesterday.streak, 3);
    expect(
      state(
        dayTotals: {...yesterday.dayTotals, dayKeyOf(today): 1},
      ).streak,
      4,
    );
    expect(
      state(dayTotals: {dayKeyOf(addDays(today, -2)): 10}).streak,
      0,
    );
  });

  test('one rep does not finish a session today', () {
    final now = DateTime.now();
    final plan = PlanDraft(
      fullBest: 24,
      weekdays: [now.weekday, now.weekday % 7 + 1]..sort(),
    ).toPlan(now);
    final target = plan.sessionFor(now).totalReps;
    bool isDone(int reps) => state(
      dayTotals: {dayKeyOf(now): reps},
      preferences: WorkoutPreferences(trainingPlan: plan),
    ).isSessionDone(now);

    expect(isDone(1), isFalse);
    expect(isDone(target - 1), isFalse);
    expect(isDone(target), isTrue);
  });

  test('days from before sets were kept still have their reps', () {
    final day = DateTime(2026, 8, 6);
    final old = state(dayTotals: {'2026-08-06': 24});
    expect(old.marksOn(day), List.filled(24, RepMark.counted));
    expect(old.latestReps(atMost: 10), List.filled(10, RepMark.counted));
  });

  Glados3(any.sessions, any.day, any.intInRange(0, 60)).test(
    'the newest reps are the end of everything ever done',
    (sessions, oldDay, atMost) {
      final log = state(sessions: sessions);
      final days = log.dayTotals.keys.toList()..sort();
      final all = [
        for (final day in days) ...log.marksOn(DateTime.parse(day)),
      ];
      expect(all, hasLength(log.totalAllTime));

      final latest = log.latestReps(atMost: atMost);
      final from = all.length > atMost ? all.length - atMost : 0;
      expect(latest, all.sublist(from));
    },
  );
}
