//
//  pushlog
//  weight_week_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/weight/models/data/weight_entry.dart';
import 'package:pushlog/weight/models/weight_week.dart';

import '../../support/generators.dart';

void main() {
  // A Wednesday.
  final today = DateTime(2026, 12, 23);

  test('a week is its reps and the mean of its weigh-ins', () {
    final weeks = WeightWeek.upTo(
      today,
      dayTotals: const {'2026-12-21': 39, '2026-12-23': 32, '2026-12-20': 5},
      entries: const [
        WeightEntry(
          recordedOn: '2026-12-21',
          weightGrams: 82000,
          updatedAt: '',
        ),
        WeightEntry(
          recordedOn: '2026-12-22',
          weightGrams: 83000,
          updatedAt: '',
        ),
      ],
    );
    expect(weeks.last.start, DateTime(2026, 12, 21));
    expect(weeks.last.reps, 71);
    expect(weeks.last.grams, 82500);
    expect(weeks[weeks.length - 2].reps, 5);
    expect(weeks[weeks.length - 2].hasBoth, isFalse);
  });

  test('someone new still gets a chart', () {
    final weeks = WeightWeek.upTo(
      today,
      dayTotals: const {},
      entries: const [],
    );
    expect(weeks, hasLength(WeightWeek.fewest));
    expect(WeightWeek.rangeOf(weeks), isNull);
  });

  Glados3(
    any.day,
    any.list(
      any.combine2(
        any.day,
        any.intInRange(1, 100),
        (day, reps) => (day: day, reps: reps),
      ),
    ),
    any.list(any.weighIn),
  ).test('no week is missing and no rep is counted in the wrong one', (
    day,
    days,
    entries,
  ) {
    final totals = {for (final (:day, :reps) in days) dayKeyOf(day): reps};
    final weeks = WeightWeek.upTo(day, dayTotals: totals, entries: entries);
    expect(weeks.length, inInclusiveRange(WeightWeek.fewest, WeightWeek.most));
    expect(weeks.last.start, mondayOf(day));
    for (var index = 1; index < weeks.length; index++) {
      expect(daysBetween(weeks[index - 1].start, weeks[index].start), 7);
    }

    var inside = 0;
    for (final MapEntry(:key, value: reps) in totals.entries) {
      final date = DateTime.parse(key);
      final isInside =
          !date.isBefore(weeks.first.start) &&
          date.isBefore(addDays(weeks.last.start, 7));
      if (isInside) inside += reps;
    }
    expect(weeks.fold<int>(0, (total, week) => total + week.reps), inside);

    final range = WeightWeek.rangeOf(weeks);
    for (final week in weeks) {
      final grams = week.grams;
      if (grams == null) continue;
      expect(grams, inInclusiveRange(range!.low, range.high));
    }
  });
}
