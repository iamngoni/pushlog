//
//  pushlog
//  calendar_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/core/utils/calendar.dart';

import '../../support/generators.dart';

void main() {
  test('a day key reads the way people write dates', () {
    expect(dayKeyOf(DateTime(2026, 8, 3, 23, 59)), '2026-08-03');
  });

  test('a week starts on Monday, even for a Sunday', () {
    expect(mondayOf(DateTime(2026, 8, 30)), DateTime(2026, 8, 24));
    expect(mondayOf(DateTime(2026, 8, 31)), DateTime(2026, 8, 31));
  });

  Glados2(any.moment, any.intInRange(-900, 900)).test(
    'stepping by days and counting them back agree',
    (day, steps) {
      expect(daysBetween(day, addDays(day, steps)), steps);
      expect(daysBetween(addDays(day, steps), day), -steps);
      expect(addDays(addDays(day, steps), -steps), dateOnly(day));
    },
  );

  Glados(any.moment).test('a week holds every one of its days', (day) {
    final monday = mondayOf(day);
    expect(monday.weekday, DateTime.monday);
    expect(daysBetween(monday, day), inInclusiveRange(0, 6));
    expect(mondayOf(monday), monday);
  });

  Glados2(any.moment, any.moment).test(
    'day keys sort the way the days do',
    (a, b) {
      final order = dateOnly(a).compareTo(dateOnly(b));
      expect(dayKeyOf(a).compareTo(dayKeyOf(b)).sign, order.sign);
      expect(isSameDay(a, b), order == 0);
      expect(DateTime.parse(dayKeyOf(a)), dateOnly(a));
    },
  );
}
