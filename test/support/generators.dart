//
//  pushlog
//  generators.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/training/models/best_test.dart';
import 'package:pushlog/training/models/plan_draft.dart';
import 'package:pushlog/training/models/training_plan.dart';
import 'package:pushlog/weight/models/data/weight_entry.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';
import 'package:pushlog/workout/models/data/workout_snapshot.dart';

/// Made-up training, for tests that have to hold for all of it.
extension PushlogAny on Any {
  /// Any day over three years, so leap days and year ends come up.
  Generator<DateTime> get day =>
      intInRange(0, 1100).map((days) => DateTime(2026, 1, 1 + days));

  Generator<DateTime> get moment => combine2(
    day,
    intInRange(0, 24 * 60),
    (day, minute) => DateTime(day.year, day.month, day.day, 0, minute),
  );

  /// Any username the server would take.
  Generator<String> get username => listWithLengthInRange(
    3,
    21,
    choose('abcdefghijklmnopqrstuvwxyz0123456789_'.split('')),
  ).map((letters) => letters.join());

  Generator<RepMark> get measuredRep => combine2(
    intInRange(RepMark.shallowest, RepMark.deepest + 1),
    intInRange(8, 80),
    (depth, tenths) => RepMark.measured(
      depth: depth,
      time: Duration(milliseconds: tenths * 100),
    ),
  );

  Generator<RepMark> get rep => combine2(
    measuredRep,
    intInRange(0, 5),
    (mark, dice) => switch (dice) {
      0 => RepMark.byHand,
      1 => RepMark.counted,
      _ => mark,
    },
  );

  /// A set by camera, by hand, or from before depth was saved. Sometimes the
  /// count was corrected and no longer matches its marks.
  Generator<WorkoutSession> sessionAt(Generator<DateTime> time) => combine5(
    time,
    intInRange(1, 40),
    listWithLengthInRange(0, 40, measuredRep),
    intInRange(0, 3),
    intInRange(0, 1000000),
    (at, reps, marks, kind, id) => WorkoutSession(
      id: 'session-$id',
      date: at,
      reps: reps,
      source: kind == 0 ? WorkoutSource.manual : WorkoutSource.live,
      duration: kind == 0 ? null : Duration(seconds: reps * 3),
      averageRepDuration: kind == 0 ? null : const Duration(seconds: 3),
      repMarks: kind == 2 ? marks : const [],
    ),
  );

  Generator<WorkoutSession> get session => sessionAt(moment);

  Generator<List<WorkoutSession>> get sessions =>
      listWithLengthInRange(0, 14, session).map(
        (list) =>
            {for (final session in list) session.id: session}.values.toList(),
      );

  /// Every way of training two to five days a week.
  Generator<List<int>> get weekdays => choose([
    for (var mask = 0; mask < 128; mask++)
      if ([
            for (var day = 1; day <= 7; day++)
              if (mask & (1 << (day - 1)) != 0) day,
          ]
          case final days
          when days.length >= PlanDraft.fewestDays &&
              days.length <= PlanDraft.mostDays)
        days,
  ]);

  Generator<PlanDraft> get draft => combine5(
    intInRange(1, 80),
    choose(PlanDraft.lengths),
    weekdays,
    choose(TrainingGoal.values),
    choose([true, false]),
    (best, weeks, days, goal, isOnKnees) => PlanDraft(
      fullBest: best,
      kneesBest: best,
      isOnKnees: isOnKnees,
      weekdays: days,
      goal: goal,
      weeks: weeks,
    ),
  );

  Generator<TrainingPlan> get plan => combine2(draft, moment, (draft, at) {
    return draft.toPlan(at);
  });

  /// A plan someone has retested along the way.
  Generator<TrainingPlan> get testedPlan => combine2(
    plan,
    listWithLengthInRange(
      0,
      3,
      combine2(
        intInRange(0, 16 * 7),
        intInRange(1, 90),
        (day, reps) => (day: day, reps: reps),
      ),
    ),
    (plan, tests) =>
        ([
          ...tests,
        ]..sort((a, b) => a.day.compareTo(b.day))).fold(
          plan,
          (plan, test) => plan.withTest(
            BestTest(date: addDays(plan.startDate, test.day), reps: test.reps),
          ),
        ),
  );

  /// When each setting was changed. Some of them never were.
  Generator<Map<String, DateTime>> get settingTimes =>
      listWithLength(
        WorkoutPreferences.names.length,
        combine2(
          choose([true, false]),
          moment,
          (isKnown, at) => isKnown ? at.toUtc() : null,
        ),
      ).map((times) {
        final changedAt = {
          for (final (index, name) in WorkoutPreferences.names.indexed)
            name: ?times[index],
        };
        // The hour and the minute are chosen together.
        final [hour, minute] = WorkoutPreferences.reminderTime;
        if (changedAt[hour] case final at?) {
          changedAt[minute] = at;
        } else {
          changedAt.remove(minute);
        }
        return changedAt;
      });

  /// Everything someone can choose, with or without a plan, from before
  /// anyone noted when that was or after.
  Generator<WorkoutPreferences> get settings => combine5(
    listWithLength(7, choose([true, false])),
    intInRange(0, 24),
    intInRange(0, 60),
    choose([true, false]).bind(
      (hasPlan) => hasPlan
          ? testedPlan.map<TrainingPlan?>((plan) => plan)
          : always(null),
    ),
    settingTimes,
    (switches, hour, minute, plan, changedAt) => WorkoutPreferences(
      remindersEnabled: switches[0],
      reminderHour: hour,
      reminderMinute: minute,
      smartReminderCopyEnabled: switches[1],
      streakRemindersEnabled: switches[2],
      comebackRemindersEnabled: switches[3],
      competitionNotificationsEnabled: switches[4],
      healthSyncEnabled: switches[5],
      watchEnabled: switches[6],
      trainingPlan: plan,
      changedAt: changedAt,
    ),
  );

  Generator<WeightEntry> get weighIn => combine2(
    day,
    intInRange(40000, 140000),
    (day, grams) => WeightEntry(
      recordedOn: dayKeyOf(day),
      weightGrams: grams,
      updatedAt: '',
    ),
  );

  /// The settings on one phone, where some of them were changed. Like a
  /// correction, each change is made at its own time.
  Generator<WorkoutPreferences> get changedSettings => combine3(
    intInRange(0, 6),
    intInRange(0, 6),
    intInRange(0, 6),
    (hour, reminders, plan) {
      DateTime at(int change) => DateTime.utc(2026, 12, 20, change);
      return WorkoutPreferences(
        reminderHour: hour == 0 ? 19 : hour,
        remindersEnabled: reminders.isOdd,
        trainingPlan: plan == 0
            ? null
            : PlanDraft(fullBest: 10 + plan).toPlan(DateTime(2026, 12)),
        changedAt: {
          if (hour > 0)
            for (final name in WorkoutPreferences.reminderTime) name: at(hour),
          if (reminders > 0) 'remindersEnabled': at(reminders),
          if (plan > 0) 'trainingPlan': at(plan),
        },
      );
    },
  );

  /// One phone's copy from an app before 1.3.0, all of it backed up. Those
  /// never said when a count was corrected or a setting changed.
  Generator<WorkoutSnapshot> get olderSnapshot => combine4(
    listWithLengthInRange(
      0,
      10,
      combine2(
        intInRange(0, 12),
        intInRange(1, 40),
        (id, reps) => WorkoutSession(
          id: 'set-$id',
          date: DateTime(2026, 12, 1 + id, 7),
          reps: reps,
          source: WorkoutSource.live,
        ),
      ),
    ),
    intInRange(0, 24),
    choose([true, false]),
    moment,
    (sessions, hour, hasReminders, updatedAt) => WorkoutSnapshot(
      sessions: {
        for (final session in sessions) session.id: session,
      }.values.toList(),
      preferences: WorkoutPreferences(
        reminderHour: hour,
        remindersEnabled: hasReminders,
      ),
      updatedAt: updatedAt,
      lastSyncedAt: updatedAt,
    ).normalized(),
  );

  /// One phone's copy of someone's training. Ids come from a small pool, so
  /// two of these often hold the same sets.
  Generator<WorkoutSnapshot> get snapshot => combine5(
    listWithLengthInRange(
      0,
      10,
      combine4(
        intInRange(0, 12),
        intInRange(1, 40),
        intInRange(0, 5),
        choose([true, false]),
        (id, reps, edit, isInHealth) => WorkoutSession(
          id: 'set-$id',
          date: DateTime(2026, 12, 1 + id, 7),
          // The first copy of a set is the same everywhere. Only a
          // correction changes it, and each one is made at its own time.
          reps: edit == 0 ? 20 + id : reps,
          source: WorkoutSource.live,
          editedAt: edit == 0 ? null : DateTime.utc(2026, 12, 20, edit, reps),
          isInHealth: isInHealth,
        ),
      ),
    ),
    listWithLengthInRange(0, 4, intInRange(0, 12)),
    intInRange(0, 16),
    moment,
    changedSettings,
    (
      sessions,
      deleted,
      cleared,
      updatedAt,
      preferences,
    ) {
      final gone = {for (final id in deleted) 'set-$id'};
      final clearedAt = cleared < 12 ? null : DateTime(2026, 12, cleared, 12);
      return WorkoutSnapshot(
        sessions: [
          for (final session in {
            for (final session in sessions) session.id: session,
          }.values)
            if (!gone.contains(session.id) &&
                (clearedAt == null || session.date.isAfter(clearedAt)))
              session,
        ],
        preferences: preferences,
        updatedAt: updatedAt,
        deletedSessionIds: gone.toList(),
        historyClearedAt: clearedAt,
      ).normalized();
    },
  );
}
