//
//  pushlog
//  month_summary_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/history/models/month_summary.dart';

import '../../support/generators.dart';

void main() {
  test('rest is not a day of zero', () {
    final december = MonthSummary.of(DateTime(2026, 12), const {
      '2026-11-30': 99,
      '2026-12-01': 30,
      '2026-12-03': 40,
      '2026-12-04': 0,
      '2027-01-01': 99,
    });
    expect(december.reps, 70);
    expect(december.daysTrained, 2);
    expect(december.best, 40);
    expect(december.average, 35);
  });

  test('an empty month has nothing to average', () {
    final month = MonthSummary.of(DateTime(2026, 2), const {});
    expect(month.reps, 0);
    expect(month.average, 0);
  });

  Glados(
    any.list(
      any.combine2(
        any.day,
        any.intInRange(0, 200),
        (day, reps) => (day: day, reps: reps),
      ),
    ),
  ).test('every rep belongs to exactly one month', (days) {
    final totals = {
      for (final (:day, :reps) in days) dayKeyOf(day): reps,
    };
    var reps = 0;
    for (var month = 0; month < 37; month++) {
      final summary = MonthSummary.of(DateTime(2026, 1 + month), totals);
      reps += summary.reps;
      if (summary.daysTrained == 0) continue;
      expect(summary.average, inInclusiveRange(1, summary.best));
    }
    expect(reps, totals.values.fold(0, (sum, count) => sum + count));
  });
}
