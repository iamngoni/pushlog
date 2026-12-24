//
//  pushlog
//  rep_marks_geometry_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/core/views/widgets/rep_marks_geometry.dart';

void main() {
  test('two reps look like two reps, not like two walls', () {
    final marks = RepMarksGeometry.fit(width: 320, sets: const [2]);
    expect(marks.markWidth, RepMarksGeometry.widest);
    expect(marks.xOf(1) + marks.markWidth, closeTo(320, 0.001));
  });

  test('sets stand apart from each other', () {
    final marks = RepMarksGeometry.fit(
      width: 320,
      sets: const [3, 3],
      setGap: 12,
    );
    final within = marks.xOf(1) - marks.xOf(0);
    final between = marks.xOf(3) - marks.xOf(2);
    expect(between - within, closeTo(12, 0.001));
  });

  test('nothing to draw is nothing to tap', () {
    final marks = RepMarksGeometry.fit(width: 320, sets: const [0]);
    expect(marks.count, 0);
    expect(marks.width, 0);
    expect(marks.indexAt(100), isNull);
  });

  Glados3(
    any.doubleInRange(120, 900),
    any.listWithLengthInRange(1, 6, any.intInRange(0, 40)),
    any.intInRange(0, 10),
  ).test('every mark is on the lane, in order, and can be tapped', (
    width,
    sets,
    setGap,
  ) {
    final marks = RepMarksGeometry.fit(
      width: width,
      sets: sets,
      setGap: setGap.toDouble(),
    );
    expect(marks.count, sets.fold<int>(0, (total, reps) => total + reps));
    expect(marks.width, lessThanOrEqualTo(width + 0.001));
    for (var rep = 0; rep < marks.count; rep++) {
      if (rep > 0) {
        expect(marks.xOf(rep), greaterThan(marks.xOf(rep - 1)));
      }
      expect(marks.indexAt(marks.xOf(rep) + marks.markWidth / 2), rep);
    }
  });
}
