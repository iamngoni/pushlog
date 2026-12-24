//
//  pushlog
//  day_log_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/workout/models/data/day_log.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';

import '../../support/generators.dart';

void main() {
  final day = DateTime(2026, 12, 23);

  WorkoutSession set(
    int minute, {
    int reps = 14,
    int seconds = 36,
    int? effort,
    double? heartRate,
    double? calories,
  }) => WorkoutSession(
    id: 'set-$minute',
    date: day.add(Duration(hours: 7, minutes: minute)),
    reps: reps,
    source: WorkoutSource.live,
    duration: Duration(seconds: seconds),
    averageRepDuration: const Duration(milliseconds: 2600),
    effortScore: effort,
    latestHeartRate: heartRate,
    activeCalories: calories,
  );

  test('tells the time spent moving from the time it all took', () {
    final log = DayLog.of(day, [set(10), set(0), set(5)]);
    expect(log.timeCounted, const Duration(seconds: 108));
    // The first set was saved when it ended, so it began 36 seconds earlier.
    expect(log.span, const Duration(minutes: 10, seconds: 36));
    expect(log.timePerRep, const Duration(milliseconds: 2600));
  });

  test('says what the watch saw, and nothing when there was no watch', () {
    final log = DayLog.of(day, [
      set(0, effort: 6, heartRate: 120, calories: 6.2),
      set(5, effort: 8, heartRate: 131, calories: 6.4),
      set(10, heartRate: 0),
    ]);
    expect(log.effort, 8);
    expect(log.heartRate, 126);
    expect(log.calories, 13);

    final bare = DayLog.of(day, [set(0)]);
    expect(bare.effort, isNull);
    expect(bare.heartRate, isNull);
    expect(bare.calories, isNull);
  });

  Glados(any.sessions).test('every set is in exactly one day', (sessions) {
    final days = DayLog.group(sessions);
    expect(
      days.values.fold<int>(0, (total, log) => total + log.sessions.length),
      sessions.length,
    );
    for (final MapEntry(:key, value: log) in days.entries) {
      expect(dayKeyOf(log.date), key);
      final alone = DayLog.of(log.date, sessions);
      expect(alone.reps, log.reps);
      expect(alone.sessions.toSet(), log.sessions.toSet());
      expect(log.marks, hasLength(log.reps));
      expect(log.repsByHand, inInclusiveRange(0, log.reps));
      for (var index = 1; index < log.sessions.length; index++) {
        expect(
          log.sessions[index].date.isBefore(log.sessions[index - 1].date),
          isFalse,
        );
      }
      final depth = log.averageDepth;
      if (depth != null) {
        expect(depth, inInclusiveRange(RepMark.shallowest, RepMark.deepest));
      }
    }
  });
}
