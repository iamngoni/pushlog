//
//  pushlog
//  month_summary.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pushlog/core/utils/calendar.dart';

part 'month_summary.freezed.dart';

/// One month of day totals.
@freezed
abstract class MonthSummary with _$MonthSummary {
  const factory MonthSummary({
    required DateTime month,
    required int reps,
    required int daysTrained,
    required int best,
  }) = _MonthSummary;

  const MonthSummary._();

  factory MonthSummary.of(DateTime month, Map<String, int> dayTotals) {
    var reps = 0;
    var days = 0;
    var best = 0;
    for (var day = month; day.month == month.month; day = addDays(day, 1)) {
      final count = dayTotals[dayKeyOf(day)] ?? 0;
      if (count <= 0) continue;
      reps += count;
      days++;
      best = math.max(best, count);
    }
    return MonthSummary(
      month: month,
      reps: reps,
      daysTrained: days,
      best: best,
    );
  }

  /// Mean of the days that were trained. Rest is not a day of zero.
  int get average => daysTrained == 0 ? 0 : (reps / daysTrained).round();
}
