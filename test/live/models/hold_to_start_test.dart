//
//  pushlog
//  hold_to_start_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/live/models/hold_step.dart';
import 'package:pushlog/live/models/hold_to_start.dart';

void main() {
  final start = DateTime(2026, 12, 23, 7);

  test('starts by itself after holding still at the top', () {
    final hold = HoldToStart();
    HoldStep at(int milliseconds) => hold.update(
      now: start.add(Duration(milliseconds: milliseconds)),
      isReady: true,
      isFlat: true,
      closeness: 1.02,
    );
    expect(at(0), HoldStep.hold);
    expect(at(1100), HoldStep.hold);
    expect(hold.progress, closeTo(0.5, 0.01));
    expect(at(2200), HoldStep.start);
  });

  test('a phone that is not on the floor measures the top again', () {
    final hold = HoldToStart();
    expect(
      hold.update(now: start, isReady: true, isFlat: false, closeness: 1),
      HoldStep.measureAgain,
    );
    expect(
      hold.update(now: start, isReady: false, isFlat: false, closeness: null),
      HoldStep.wait,
    );
  });

  Glados(
    any.listWithLengthInRange(
      1,
      80,
      any.combine4(
        any.intInRange(10, 400),
        any.intInRange(0, 12),
        any.intInRange(0, 12),
        any.doubleInRange(0.85, 1.15),
        (elapsed, ready, flat, closeness) => (
          elapsed: elapsed,
          isReady: ready > 0,
          isFlat: flat > 0,
          closeness: closeness,
        ),
      ),
    ),
  ).test('never starts on anyone who has not held still for long enough', (
    frames,
  ) {
    final hold = HoldToStart();
    var now = start;
    DateTime? stillSince;
    for (final frame in frames) {
      now = now.add(Duration(milliseconds: frame.elapsed));
      final step = hold.update(
        now: now,
        isReady: frame.isReady,
        isFlat: frame.isFlat,
        closeness: frame.closeness,
      );
      final isStill =
          frame.isReady &&
          frame.isFlat &&
          (frame.closeness - 1).abs() <= hold.drift;
      stillSince = isStill ? stillSince ?? now : null;
      final hasHeld =
          stillSince != null && now.difference(stillSince) >= hold.holdFor;
      expect(step == HoldStep.start, hasHeld);
      expect(hold.progress, inInclusiveRange(0, 1));
      if (!isStill) expect(hold.progress, 0);
      if (step == HoldStep.start) return;
    }
  });
}
