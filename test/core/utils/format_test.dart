//
//  pushlog
//  format_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/l10n/gen/app_localizations_en.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test('a stopwatch shows hours only once there are some', () {
    expect(formatStopwatch(const Duration(seconds: 19)), '0:19');
    expect(formatStopwatch(const Duration(minutes: 12, seconds: 5)), '12:05');
    expect(
      formatStopwatch(const Duration(hours: 1, minutes: 2, seconds: 3)),
      '1:02:03',
    );
    expect(formatStopwatch(const Duration(seconds: -4)), '0:00');
  });

  Glados(any.intInRange(0, 359999)).test(
    'a stopwatch reads back to the same number of seconds',
    (seconds) {
      final parts = formatStopwatch(Duration(seconds: seconds)).split(':');
      expect(
        parts.fold(0, (total, part) => total * 60 + int.parse(part)),
        seconds,
      );
      for (final part in parts.skip(1)) {
        expect(part, hasLength(2));
      }
    },
  );

  test('lengths are said the way people say them', () {
    expect(
      formatLength(const Duration(seconds: 20), l10n),
      l10n.lessThanAMinute,
    );
    expect(formatLength(const Duration(minutes: 13), l10n), '13 minutes');
    expect(formatLength(const Duration(minutes: 65), l10n), '1 h 5 min');
    expect(
      formatExactLength(const Duration(minutes: 9, seconds: 12), l10n),
      '9 min 12 s',
    );
  });

  test('a month only names its year when it is not this one', () {
    final now = DateTime(2026, 12, 23);
    expect(formatMonth(DateTime(2026, 8), now: now), 'August');
    expect(formatMonth(DateTime(2025, 8), now: now), 'August 2025');
  });
}
