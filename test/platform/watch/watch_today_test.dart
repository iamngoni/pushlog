//
//  pushlog
//  watch_today_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/platform/watch/watch_entry.dart';
import 'package:pushlog/platform/watch/watch_today.dart';
import 'package:pushlog/training/models/plan_draft.dart';
import 'package:pushlog/training/models/training_plan.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

import '../../support/generators.dart';

void main() {
  WorkoutLoaded state({
    TrainingPlan? plan,
    List<WorkoutSession> sessions = const [],
    List<String> deleted = const [],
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
      dayTotals: totals,
      sessions: sessions,
      preferences: WorkoutPreferences(trainingPlan: plan),
      deletedSessionIds: deleted,
    );
  }

  test('tells the watch what today asks for, and what comes next', () {
    // A Monday, for three days a week.
    final start = DateTime(2026, 12, 21);
    final plan = const PlanDraft(fullBest: 24).toPlan(start);
    final today = WatchToday.of(
      state(
        plan: plan,
        sessions: [
          WorkoutSession(
            id: 'by-camera',
            date: start.add(const Duration(hours: 7)),
            reps: 2,
            source: WorkoutSource.live,
            repMarks: [RepMark.measured(depth: 93)],
          ),
          WorkoutSession(
            id: 'watch-1',
            date: start.add(const Duration(hours: 8)),
            reps: 1,
            source: WorkoutSource.manual,
          ),
        ],
        deleted: const ['watch-0', 'some-other-set'],
      ),
      start.add(const Duration(hours: 9)),
      owner: 'alex',
    );
    expect(today.day, '2026-12-21');
    expect((today.reps, today.sets, today.repsPerSet), (3, 3, 12));
    expect(today.marks, [93, 0, 0]);
    expect(today.kept, ['watch-1', 'watch-0']);
    expect(today.ahead.first.day, '2026-12-23');
    expect(today.ahead, hasLength(WatchToday.daysAhead));
  });

  test('asks for nothing on a day off, or without a plan', () {
    final start = DateTime(2026, 12, 21);
    final plan = const PlanDraft(fullBest: 24).toPlan(start);
    final off = WatchToday.of(
      state(plan: plan),
      addDays(start, 1),
      owner: 'alex',
    );
    expect((off.sets, off.repsPerSet), (0, 0));
    expect(off.ahead, isNotEmpty);
    final free = WatchToday.of(state(), start, owner: 'alex');
    expect(free.sets, 0);
    expect(free.ahead, isEmpty);
  });

  test('a rep keeps its meaning in one number', () {
    expect(WatchToday.levelOf(RepMark.measured(depth: 93)), 93);
    expect(WatchToday.levelOf(RepMark.counted), 1);
    expect(WatchToday.levelOf(RepMark.byHand), 0);
  });

  test('an entry becomes a set at the moment it was pressed', () {
    final at = DateTime(2026, 12, 22, 23, 58);
    final entry = WatchEntry(
      id: 'watch-1',
      reps: 10,
      at: at.millisecondsSinceEpoch,
      owner: 'alex',
    );
    final session = entry.toSession();
    expect(session.id, 'watch-1');
    expect(session.date, at);
    expect(session.source, WorkoutSource.manual);
    expect(WatchEntry.fromJson(entry.toJson()), entry);
  });

  Glados3(any.testedPlan, any.intInRange(0, 130), any.sessions).test(
    'stays small enough to send, and is never wrong about the count',
    (plan, dayInPlan, sessions) {
      final day = addDays(plan.startDate, dayInPlan);
      final known = state(
        plan: plan,
        sessions: [
          for (final session in sessions)
            session.copyWith(date: day.add(const Duration(hours: 7))),
        ],
      );
      final today = WatchToday.of(known, day, owner: 'alex');
      expect(today.reps, known.countOn(day));
      expect(
        today.marks.length,
        today.reps.clamp(0, WatchToday.mostMarks),
      );
      expect(
        today.sets * today.repsPerSet,
        plan.isFinished(day) ? 0 : plan.sessionFor(day).totalReps,
      );
      expect(today.ahead.length, lessThanOrEqualTo(WatchToday.daysAhead));
      var last = today.day;
      for (final next in today.ahead) {
        expect(next.day.compareTo(last), greaterThan(0));
        expect(plan.isTrainingDay(DateTime.parse(next.day)), isTrue);
        last = next.day;
      }
      expect(WatchToday.fromJson(today.toJson()), today);
    },
  );
}
