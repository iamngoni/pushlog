//
//  pushlog
//  weight_chart_geometry_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/weight/models/weight_week.dart';
import 'package:pushlog/weight/views/widgets/weight_chart_geometry.dart';

void main() {
  WeightChartGeometry chart(List<({int reps, int grams})> values) =>
      WeightChartGeometry(
        pitch: 38,
        weeks: [
          for (final (index, week) in values.indexed)
            WeightWeek(
              start: addDays(DateTime(2026, 9, 7), index * 7),
              reps: week.reps,
              grams: week.grams,
            ),
        ],
      );

  test('a glass of water does not look like a landslide', () {
    final geometry = chart([
      (reps: 40, grams: 82000),
      (reps: 40, grams: 82300),
    ]);
    final moved = (geometry.yOf(82000) - geometry.yOf(82300)).abs();
    const whole = WeightChartGeometry.lineBottom - WeightChartGeometry.lineTop;
    expect(moved / whole, closeTo(0.2, 0.001));
  });

  Glados(
    any.listWithLengthInRange(
      1,
      53,
      any.combine2(
        any.intInRange(0, 400),
        any.intInRange(40000, 140000),
        (reps, grams) => (reps: reps, grams: grams),
      ),
    ),
  ).test('every week can be tapped, and nothing leaves the chart', (values) {
    final geometry = chart(values);
    for (final (index, week) in geometry.weeks.indexed) {
      expect(geometry.indexAt(geometry.xOf(index)), index);
      expect(
        geometry.yOf(week.grams!),
        inInclusiveRange(
          WeightChartGeometry.lineTop - 0.001,
          WeightChartGeometry.lineBottom + 0.001,
        ),
      );
      final bar = geometry.barOf(week.reps);
      expect(bar, inInclusiveRange(0, WeightChartGeometry.tallestBar));
      // Someone who trained can always see that they did.
      expect(bar > 0, week.reps > 0);
    }
    // A finger can slide off either end.
    expect(geometry.indexAt(-50), 0);
    expect(geometry.indexAt(geometry.width + 50), values.length - 1);
  });
}
