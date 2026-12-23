//
//  pushlog
//  name_spot_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:glados/glados.dart';
import 'package:pushlog/friends/models/name_spot.dart';

void main() {
  test('a name that fits goes on the colour', () {
    final spot = NameSpot.of(name: 40, filled: 120, lane: 260);
    expect(spot.isInside, isTrue);
    expect(spot.left, 10);
  });

  test('a short lane has its name next to it', () {
    final spot = NameSpot.of(name: 40, filled: 30, lane: 260);
    expect(spot.isInside, isFalse);
    expect(spot.left, 38);
  });

  test('nobody has started yet', () {
    final spot = NameSpot.of(name: 40, filled: 0, lane: 260);
    expect(spot.isInside, isFalse);
    expect(spot.left, 10);
  });

  group('whatever the name and the lane,', () {
    final lanes = any.combine3(
      any.intInRange(1, 400),
      any.intInRange(0, 101),
      any.intInRange(60, 420),
      (name, percent, lane) => (
        name: name.toDouble(),
        filled: lane * percent / 100,
        lane: lane.toDouble(),
      ),
    );

    NameSpot spotFor(({double name, double filled, double lane}) it) =>
        NameSpot.of(name: it.name, filled: it.filled, lane: it.lane);

    Glados(lanes).test('it stays on the lane', (it) {
      final spot = spotFor(it);
      expect(spot.left, greaterThanOrEqualTo(0));
      expect(spot.width, greaterThanOrEqualTo(0));
      expect(spot.left + spot.width, lessThanOrEqualTo(it.lane + 0.001));
    });

    Glados(lanes).test('it never lies across the end of the colour', (it) {
      final spot = spotFor(it);
      if (spot.isInside) {
        expect(spot.left + spot.width, lessThanOrEqualTo(it.filled));
      } else {
        expect(spot.left, greaterThanOrEqualTo(it.filled));
      }
    });

    Glados(lanes).test('it is only squeezed when neither side has room', (it) {
      final spot = spotFor(it);
      final inside = it.filled - NameSpot.edge * 2;
      final beside = it.lane - it.filled - NameSpot.edge;
      if (it.name <= math.max(inside, beside)) {
        expect(spot.width, greaterThanOrEqualTo(it.name));
      } else {
        expect(spot.width, greaterThanOrEqualTo(math.max(inside, beside)));
      }
    });
  });
}
