//
//  pushlog
//  rep_field_layout_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/settings/models/rep_field_layout.dart';

void main() {
  test('someone new has an empty block, not a broken one', () {
    final layout = RepFieldLayout.of(reps: 0, width: 338);
    expect(layout.shown, 0);
    expect(layout.height, 0);
  });

  test('a few hundred reps are drawn large', () {
    final layout = RepFieldLayout.of(reps: 300, width: 338);
    expect(layout.pitch, RepFieldLayout.widest);
    expect(layout.shown, 300);
  });

  test('a lifetime of reps shows the newest ones', () {
    final layout = RepFieldLayout.of(reps: 500000, width: 338);
    expect(layout.shown, lessThan(500000));
    expect(layout.shown, greaterThan(10000));
  });

  Glados2(any.intInRange(1, 60000), any.doubleInRange(200, 700)).test(
    'every rep that is shown has a place inside the block',
    (reps, width) {
      final layout = RepFieldLayout.of(reps: reps, width: width);
      expect(layout.shown, inInclusiveRange(1, reps));
      expect(
        layout.rows * layout.perRow,
        greaterThanOrEqualTo(layout.shown),
      );
      expect(layout.height, lessThanOrEqualTo(260 + layout.rowPitch));
      expect(
        (layout.perRow - 1) * layout.pitch + layout.markWidth,
        lessThanOrEqualTo(width + 0.001),
      );
      if (layout.shown < reps) {
        expect(layout.pitch, RepFieldLayout.narrowestEver);
      }
    },
  );

  Glados2(any.intInRange(1, 60000), any.intInRange(1, 5000)).test(
    'more reps never makes a mark larger',
    (reps, more) {
      final before = RepFieldLayout.of(reps: reps, width: 338);
      final after = RepFieldLayout.of(reps: reps + more, width: 338);
      expect(after.pitch, lessThanOrEqualTo(before.pitch));
      expect(after.shown, greaterThanOrEqualTo(before.shown));
    },
  );
}
