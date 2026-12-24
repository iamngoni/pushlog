//
//  pushlog
//  day_log.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';

part 'day_log.freezed.dart';

/// Everything done on one day, in the order it was done.
@freezed
abstract class DayLog with _$DayLog {
  const factory DayLog({
    required DateTime date,
    @Default(<WorkoutSession>[]) List<WorkoutSession> sessions,
  }) = _DayLog;

  const DayLog._();

  factory DayLog.of(DateTime date, Iterable<WorkoutSession> history) => DayLog(
    date: dateOnly(date),
    sessions: [
      for (final session in history)
        if (isSameDay(session.date, date)) session,
    ]..sort((a, b) => a.date.compareTo(b.date)),
  );

  /// A whole history by day key, for pages that show many days at once.
  static Map<String, DayLog> group(Iterable<WorkoutSession> history) {
    final byDay = <String, List<WorkoutSession>>{};
    for (final session in history) {
      byDay.putIfAbsent(dayKeyOf(session.date), () => []).add(session);
    }
    return {
      for (final MapEntry(:key, value: sessions) in byDay.entries)
        key: DayLog(
          date: dateOnly(sessions.first.date),
          sessions: sessions..sort((a, b) => a.date.compareTo(b.date)),
        ),
    };
  }

  int get reps => sessions.fold(0, (total, session) => total + session.reps);

  /// One mark for every rep of the day.
  List<RepMark> get marks => [for (final session in sessions) ...session.marks];

  int get repsByHand =>
      sessions.fold(0, (total, session) => total + session.repsByHand);

  int? get averageDepth => averageDepthOf(marks);

  static int? averageDepthOf(Iterable<RepMark> marks) {
    final depths = [
      for (final mark in marks)
        if (mark.isMeasured) mark.depth!,
    ];
    if (depths.isEmpty) return null;
    return (depths.reduce((a, b) => a + b) / depths.length).round();
  }

  /// Time spent doing push-ups, not counting the rest between sets. Null
  /// when nothing was timed.
  Duration? get timeCounted {
    final timed = sessions.map((s) => s.duration).nonNulls;
    if (timed.isEmpty) return null;
    return timed.reduce((a, b) => a + b);
  }

  /// From the start of the first set to the end of the last, rest included.
  Duration get span {
    if (sessions.isEmpty) return Duration.zero;
    final first = sessions.first;
    final began = first.date.subtract(first.duration ?? Duration.zero);
    return sessions.last.date.difference(began);
  }

  /// The hardest set of the day, on the 1 to 10 scale.
  int? get effort {
    final scores = sessions.map((s) => s.effortScore).nonNulls;
    return scores.isEmpty ? null : scores.reduce((a, b) => a > b ? a : b);
  }

  /// Mean of the heart rates that were recorded, weighted by nothing: each
  /// set stores a single reading.
  int? get heartRate {
    final readings = sessions
        .map((s) => s.latestHeartRate)
        .nonNulls
        .where((bpm) => bpm > 0);
    if (readings.isEmpty) return null;
    return (readings.reduce((a, b) => a + b) / readings.length).round();
  }

  int? get calories {
    final burned = sessions
        .map((s) => s.activeCalories)
        .nonNulls
        .where((kcal) => kcal > 0);
    if (burned.isEmpty) return null;
    return burned.reduce((a, b) => a + b).round();
  }

  /// Mean time per rep, from the reps that were timed.
  Duration? get timePerRep {
    var total = Duration.zero;
    var reps = 0;
    for (final session in sessions) {
      final average = session.averageRepDuration;
      if (average == null || session.source != WorkoutSource.live) continue;
      final counted = session.reps - session.repsByHand;
      if (counted <= 0) continue;
      total += average * counted;
      reps += counted;
    }
    return reps == 0 ? null : total ~/ reps;
  }
}
