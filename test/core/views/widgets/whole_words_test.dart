//
//  pushlog
//  whole_words_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' show any;
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/shrinking_text.dart';
import 'package:pushlog/core/views/widgets/whole_words.dart';

import '../../../support/cut_words.dart';
import '../../../support/fonts.dart';
import '../../../support/generators.dart';

void main() {
  const ink = Color(0xFF000000);

  setUpAll(loadFonts);

  Future<void> draw(
    WidgetTester tester,
    Widget words, {
    required double width,
    double scale = 1,
  }) => tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: width, child: words),
        ),
      ),
    ),
  );

  testWidgets('words that fit keep their size', (tester) async {
    final style = AppType.number(31, color: ink);
    await draw(
      tester,
      WholeWords('12 reps to catch maya', style: style),
      width: 200,
    );
    expect(tester.widget<Text>(find.byType(Text)).style, style);
  });

  testWidgets('whoever is named, nothing is cut or broken', (tester) async {
    // The same names and phones every time.
    final random = Random(20261223);
    for (var round = 0; round < 150; round++) {
      final name = any.username(random, 40).value;
      final width = 90 + random.nextInt(280).toDouble();
      final scale = 1 + random.nextInt(5) / 10;
      final reason = '$name in $width at $scale';
      final style = random.nextBool()
          ? AppType.number(31, color: ink)
          : AppType.section(ink);

      await draw(
        tester,
        WholeWords('12 reps to catch $name', style: style),
        width: width,
        scale: scale,
      );
      expect(cutWords(tester), isEmpty, reason: reason);

      await draw(
        tester,
        ShrinkingText(name, style: style),
        width: width,
        scale: scale,
      );
      expect(cutWords(tester), isEmpty, reason: reason);
      expect(
        tester.getSize(find.byType(ShrinkingText)).width,
        lessThanOrEqualTo(width),
        reason: reason,
      );
    }
  });
}
