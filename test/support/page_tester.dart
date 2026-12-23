//
//  pushlog
//  page_tester.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'demo_app.dart';

extension PageTester on WidgetTester {
  /// Opens a page on a phone of this [size].
  Future<void> open(
    DemoApp app, {
    Size size = const Size(402, 874),
    EdgeInsets inset = const EdgeInsets.only(top: 62, bottom: 34),
    int textPercent = 100,
  }) async {
    addTearDown(app.close);
    takePhone(size: size, inset: inset);
    await pumpWidget(app.widget(textPercent: textPercent));
    await rest();
  }

  /// Lays out everything that follows for a phone of this [size].
  void takePhone({
    Size size = const Size(402, 874),
    EdgeInsets inset = const EdgeInsets.only(top: 62, bottom: 34),
  }) {
    view
      ..devicePixelRatio = 1
      ..physicalSize = size
      ..padding = FakeViewPadding(top: inset.top, bottom: inset.bottom)
      ..viewPadding = FakeViewPadding(top: inset.top, bottom: inset.bottom);
    addTearDown(view.reset);
    // Takes the page down before the test ends, along with its timers. One
    // of them waits for midnight.
    addTearDown(() => pumpWidget(const SizedBox()));
  }

  /// Lets everything that moves come to a stop.
  Future<void> rest() async {
    for (var frame = 0; frame < 8; frame++) {
      await pump(const Duration(milliseconds: 100));
      // Closing a stream finishes outside the pretend clock of a test.
      await runAsync(() => Future<void>.delayed(Duration.zero));
    }
  }

  /// Taps some words, scrolling to them first if they are off the screen.
  Future<void> tapWords(String words) async {
    final target = find.text(words).last;
    if (target.hitTestable().evaluate().isEmpty) {
      await ensureVisible(target);
      await rest();
    }
    await tap(target);
    await rest();
  }
}
