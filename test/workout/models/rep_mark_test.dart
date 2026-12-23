//
//  pushlog
//  rep_mark_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/workout/models/data/rep_kind.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

import '../../support/generators.dart';

void main() {
  test('is stored as two small numbers', () {
    final mark = RepMark.measured(
      depth: 93,
      time: const Duration(milliseconds: 2640),
    );
    expect(mark.toPair(), [93, 26]);
    expect(RepMark.byHand.toPair(), [0, 0]);
  });

  test('a bad pair costs one depth, never the session', () {
    for (final pair in [
      null,
      'deep',
      const <Object?>[],
      const [93],
      const [93, 26, 1],
      const ['93', 26],
      const [12, 26],
      const [400, 26],
    ]) {
      expect(RepMark.fromPair(pair), RepMark.byHand);
    }
  });

  Glados(any.measuredRep).test('a measured rep reads back the same', (mark) {
    expect(RepMark.fromPair(mark.toPair()), mark);
    expect(mark.isMeasured, isTrue);
  });

  Glados2(any.intInRange(-500, 500), any.intInRange(-100, 100000)).test(
    'whatever is measured, the server will take it',
    (depth, tenths) {
      final [stored, time] = RepMark(
        kind: RepKind.measured,
        depth: depth,
        tenths: tenths,
      ).toPair();
      expect(stored, inInclusiveRange(RepMark.shallowest, RepMark.deepest));
      expect(time, inInclusiveRange(0, RepMark.longestTenths));
    },
  );
}
