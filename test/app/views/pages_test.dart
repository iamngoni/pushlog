//
//  pushlog
//  pages_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/cut_words.dart';
import '../../support/demo_app.dart';
import '../../support/demo_services.dart';
import '../../support/fonts.dart';
import '../../support/page_tester.dart';
import '../../support/pages.dart';

/// Opens every page there is on the phones that have the least room, and
/// on tablets both ways round.
/// Anything that sticks out fails the test by itself. Words that were cut
/// to make them fit have to be looked for.
void main() {
  setUpAll(loadFonts);
  setUp(prepareServices);

  for (final (phone, size, inset, textPercent) in const [
    (
      'the smallest phone',
      Size(320, 568),
      EdgeInsets.only(top: 20),
      100,
    ),
    (
      'a small phone with large text',
      Size(360, 640),
      EdgeInsets.only(top: 24, bottom: 24),
      140,
    ),
    (
      'a phone on its side',
      Size(844, 390),
      EdgeInsets.only(bottom: 21),
      100,
    ),
    (
      'a small tablet',
      Size(744, 1133),
      EdgeInsets.only(top: 24, bottom: 20),
      100,
    ),
    (
      'a large tablet on its side',
      Size(1376, 1032),
      EdgeInsets.only(top: 32, bottom: 25),
      100,
    ),
  ]) {
    group('on $phone,', () {
      for (final screen in pages) {
        testWidgets('${screen.name} fits', (tester) async {
          await tester.open(
            DemoApp(screen),
            size: size,
            inset: inset,
            textPercent: textPercent,
          );
          await screen.then?.call(tester);
          expect(cutWords(tester), isEmpty);
        });
      }
    });
  }
}
