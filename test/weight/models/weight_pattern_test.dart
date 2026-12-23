//
//  pushlog
//  weight_pattern_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/weight/models/weight_pattern.dart';
import 'package:pushlog/weight/models/weight_week.dart';

void main() {
  List<WeightWeek> weeks(List<({int reps, int? grams})> values) => [
    for (final (index, week) in values.indexed)
      WeightWeek(
        start: addDays(DateTime(2026, 9, 7), index * 7),
        reps: week.reps,
        grams: week.grams,
      ),
  ];

  test('more reps as the weight comes down is a link', () {
    final pattern = WeightPattern.of(
      weeks([
        (reps: 60, grams: 84000),
        (reps: 80, grams: 83500),
        (reps: 95, grams: 83100),
        (reps: 120, grams: 82400),
      ]),
    );
    expect(pattern.weeks, 4);
    expect(pattern.weighsLess, isTrue);
    expect(pattern.weighsMore, isFalse);
  });

  test('three weeks are not enough to say anything', () {
    final pattern = WeightPattern.of(
      weeks([
        (reps: 60, grams: 84000),
        (reps: 80, grams: 83500),
        (reps: 95, grams: 83100),
        (reps: 120, grams: null),
        (reps: 0, grams: 82400),
      ]),
    );
    expect(pattern.weeks, 3);
    expect(pattern.coefficient, isNull);
    expect(pattern.weighsLess || pattern.weighsMore, isFalse);
  });

  final some = any.listWithLengthInRange(
    0,
    30,
    any.combine2(
      any.intInRange(0, 200),
      any.intInRange(60000, 100000),
      (reps, grams) => (reps: reps, grams: grams.isEven ? grams : null),
    ),
  );

  Glados(some).test('never claims more than a perfect link', (values) {
    final pattern = WeightPattern.of(weeks(values));
    expect(pattern.weighsLess && pattern.weighsMore, isFalse);
    final link = pattern.coefficient;
    if (link == null) return;
    expect(pattern.weeks, greaterThanOrEqualTo(WeightPattern.fewestWeeks));
    expect(link, inInclusiveRange(-1.0001, 1.0001));
  });

  Glados(some).test('does not depend on the unit or on which week came first', (
    values,
  ) {
    final before = WeightPattern.of(weeks(values)).coefficient;
    final after = WeightPattern.of(
      weeks([
        for (final (:reps, :grams) in values.reversed)
          (reps: reps, grams: grams == null ? null : grams * 2 + 1000),
      ]),
    ).coefficient;
    if (before == null) {
      expect(after, isNull);
    } else {
      expect(after, closeTo(before, 0.0001));
    }
  });
}
