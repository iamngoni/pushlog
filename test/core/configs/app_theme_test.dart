//
//  pushlog
//  app_theme_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushlog/core/configs/app_theme.dart';

/// How far apart two colours are in lightness, as WCAG measures it: 1 when
/// they are the same, 21 for black on white.
double contrast(Color a, Color b) {
  final (light, dark) = (
    math.max(a.computeLuminance(), b.computeLuminance()),
    math.min(a.computeLuminance(), b.computeLuminance()),
  );
  return (light + 0.05) / (dark + 0.05);
}

void main() {
  const themes = {
    'light': AppTheme.light,
    'dark': AppTheme.dark,
    'finished': AppTheme.finished,
    'floor': AppTheme.floor,
  };

  // There are only four themes and a handful of pairs, so this goes through
  // all of them rather than picking some at random.
  for (final MapEntry(key: name, value: theme) in themes.entries) {
    final words = {
      'ink on the page': (theme.ink, theme.background),
      'ink2 on the page': (theme.ink2, theme.background),
      'ink3 on the page': (theme.ink3, theme.background),
      'ink on a slot': (theme.ink, theme.slot),
      'ink2 on a slot': (theme.ink2, theme.slot),
      'ink3 on a slot': (theme.ink3, theme.slot),
      'ink2 on a panel': (theme.ink2, theme.panel),
      'the main button': (theme.onAct, theme.act),
      'words on lime': (theme.onLime, theme.lime),
      'quieter words on lime': (theme.onLime2, theme.lime),
      'blue on the page': (theme.blue, theme.background),
      'blue on soft blue': (theme.blue, theme.blueSoft),
      'red on the page': (theme.red, theme.background),
      'red on soft red': (theme.red, theme.redSoft),
    };
    for (final MapEntry(key: pair, value: (ink, ground)) in words.entries) {
      test('$name: $pair can be read', () {
        expect(contrast(ink, ground), greaterThanOrEqualTo(4.5));
      });
    }

    final marks = {
      'reps added by hand': (theme.hand, theme.lime),
      'reps with a depth': (theme.onLime, theme.lime),
      'reps of a friend': (theme.otherMark, theme.other),
      // A finished day has none left.
      if (theme != AppTheme.finished) ...{
        'reps still to go': (theme.slotMark, theme.slot),
        'the target beside a count': (theme.slotMark, theme.background),
      },
    };
    for (final MapEntry(key: pair, value: (ink, ground)) in marks.entries) {
      test('$name: $pair can be made out', () {
        expect(contrast(ink, ground), greaterThanOrEqualTo(3));
      });
    }
  }
}
