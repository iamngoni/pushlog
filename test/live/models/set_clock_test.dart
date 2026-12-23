//
//  pushlog
//  set_clock_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/live/models/set_clock.dart';

void main() {
  final start = DateTime(2026, 12, 23, 7);

  test('shows nothing before a set begins', () {
    expect(SetClock().elapsed(start), Duration.zero);
  });

  test('leaves out the time spent paused', () {
    final clock = SetClock()
      ..start(start)
      ..pause(start.add(const Duration(seconds: 10)))
      ..resume(start.add(const Duration(seconds: 40)));
    expect(
      clock.elapsed(start.add(const Duration(seconds: 45))),
      const Duration(seconds: 15),
    );
  });

  Glados(
    any.listWithLengthInRange(
      0,
      40,
      any.combine2(
        any.intInRange(0, 5000),
        any.intInRange(0, 3),
        (milliseconds, press) => (wait: milliseconds, press: press),
      ),
    ),
  ).test('agrees with adding up every moment it was running', (presses) {
    final clock = SetClock()..start(start);
    var now = start;
    var ran = Duration.zero;
    var isPaused = false;
    for (final (:wait, :press) in presses) {
      now = now.add(Duration(milliseconds: wait));
      if (!isPaused) ran += Duration(milliseconds: wait);
      // Pressing pause twice, or resume while running, is a slip of a nose.
      switch (press) {
        case 0:
          clock.pause(now);
          isPaused = true;
        case 1:
          clock.resume(now);
          isPaused = false;
      }
      expect(clock.elapsed(now), ran);
      expect(clock.isPaused, isPaused);
    }
  });
}
