//
//  pushlog
//  weight_week.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/weight/models/data/weight_entry.dart';

part 'weight_week.freezed.dart';

/// A week's reps beside a week's weight.
@freezed
abstract class WeightWeek with _$WeightWeek {
  const factory WeightWeek({
    /// A Monday.
    required DateTime start,
    required int reps,

    /// Mean of the week's weigh-ins, or null when there were none.
    int? grams,
  }) = _WeightWeek;

  const WeightWeek._();

  /// Every week from the first one with anything in it to the one [day] is
  /// in, oldest first and none left out. A week off is part of the story.
  static List<WeightWeek> upTo(
    DateTime day, {
    required Map<String, int> dayTotals,
    required List<WeightEntry> entries,
  }) {
    final last = mondayOf(dateOnly(day));
    final reps = <DateTime, int>{};
    for (final MapEntry(key: dayKey, value: count) in dayTotals.entries) {
      final date = DateTime.tryParse(dayKey);
      if (date == null || count <= 0) continue;
      final week = mondayOf(date);
      reps[week] = (reps[week] ?? 0) + count;
    }
    final weighIns = <DateTime, List<int>>{};
    for (final entry in entries) {
      final date = DateTime.tryParse(entry.recordedOn);
      if (date == null) continue;
      weighIns.putIfAbsent(mondayOf(date), () => []).add(entry.weightGrams);
    }

    var first = addDays(last, -7 * (fewest - 1));
    for (final week in [...reps.keys, ...weighIns.keys]) {
      if (week.isBefore(first)) first = week;
    }
    final oldest = addDays(last, -7 * (most - 1));
    if (first.isBefore(oldest)) first = oldest;

    return [
      for (var week = first; !week.isAfter(last); week = addDays(week, 7))
        WeightWeek(
          start: week,
          reps: reps[week] ?? 0,
          grams: _mean(weighIns[week]),
        ),
    ];
  }

  /// As many as fit across a phone.
  static const int fewest = 9;

  /// A year.
  static const int most = 53;

  bool get hasBoth => reps > 0 && grams != null;

  static int? _mean(List<int>? values) => values == null
      ? null
      : (values.reduce((a, b) => a + b) / values.length).round();

  static ({int low, int high})? rangeOf(Iterable<WeightWeek> weeks) {
    final known = weeks.map((week) => week.grams).nonNulls;
    if (known.isEmpty) return null;
    return (low: known.reduce(math.min), high: known.reduce(math.max));
  }
}
