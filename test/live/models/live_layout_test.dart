//
//  pushlog
//  live_layout_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/painting.dart';
import 'package:glados/glados.dart';
import 'package:pushlog/live/models/live_layout.dart';

void main() {
  void expectInOrder(LiveLayout layout, Size size) {
    final screen = (Offset.zero & size).inflate(0.001);
    for (final area in [
      layout.readings,
      layout.figure,
      layout.words,
      layout.marks,
      layout.buttons,
    ]) {
      expect(area.width, greaterThan(0));
      expect(area.height, greaterThan(0));
      expect(screen.expandToInclude(area), screen, reason: '$area off screen');
    }
    expect(layout.words.bottom, lessThanOrEqualTo(layout.marks.top + 0.001));
    expect(layout.marks.bottom, lessThanOrEqualTo(layout.buttons.top));
    expect(layout.readings.bottom, lessThanOrEqualTo(layout.words.top + 0.001));
    expect(layout.scale, greaterThan(0));
  }

  test('a phone standing up has the number above everything else', () {
    const size = Size(402, 874);
    final layout = LiveLayout.of(
      size,
      padding: const EdgeInsets.only(top: 62, bottom: 34),
    );
    expectInOrder(layout, size);
    expect(layout.figure.bottom, lessThanOrEqualTo(layout.words.top));
    // A tap on the buttons must not also pause the set.
    expect(layout.tapArea.overlaps(layout.buttons), isFalse);
  });

  test('a phone on its side gives the number a half of its own', () {
    const size = Size(874, 402);
    final layout = LiveLayout.of(size, padding: EdgeInsets.zero);
    expectInOrder(layout, size);
    for (final area in [
      layout.readings,
      layout.words,
      layout.marks,
      layout.buttons,
    ]) {
      expect(layout.figure.overlaps(area), isFalse);
    }
  });

  Glados3(
    any.doubleInRange(320, 1400),
    any.doubleInRange(320, 1400),
    any.combine2(
      any.doubleInRange(0, 62),
      any.doubleInRange(0, 34),
      (top, bottom) => EdgeInsets.only(top: top, bottom: bottom),
    ),
  ).test('everything keeps to its own place on any screen', (
    width,
    height,
    padding,
  ) {
    // Nothing that runs the app is this short and this narrow at once.
    if (width <= height && height < 480) return;
    final size = Size(width, height);
    expectInOrder(LiveLayout.of(size, padding: padding), size);
  });

  Glados2(any.doubleInRange(0, 3), any.doubleInRange(0, 3)).test(
    'the disc grows as a face comes closer, and stops at the ring',
    (a, b) {
      final layout = LiveLayout.of(
        const Size(402, 874),
        padding: EdgeInsets.zero,
      );
      final (near, far) = a > b ? (a, b) : (b, a);
      expect(layout.discFor(near), greaterThanOrEqualTo(layout.discFor(far)));
      expect(layout.discFor(near), lessThanOrEqualTo(layout.ring + 0.001));
    },
  );
}
