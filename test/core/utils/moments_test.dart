//
//  pushlog
//  moments_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/24.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/core/utils/moments.dart';

import '../../support/generators.dart';

void main() {
  test('is simply now when nothing was changed before', () {
    final now = DateTime.utc(2026, 12, 24, 7);
    expect(momentAfter(null, at: now), now);
  });

  Glados2(any.moment, any.moment).test(
    'a change always counts as later than the one it was made over',
    (last, at) {
      final changed = momentAfter(last, at: at);
      expect(changed.isAfter(last), isTrue);
      // The clock of the phone it was made on is believed when it can be.
      expect(changed, at.isAfter(last) ? at : isNot(at));
    },
  );

  Glados2(any.moment, any.moment).test(
    'of two moments one is later, or nobody can tell',
    (one, other) {
      expect(isLater(one, other), one == other ? isNull : one.isAfter(other));
      // The same moment, told by a phone somewhere else.
      expect(isLater(one, one.toUtc()), isNull);
      expect(isLater(null, null), isNull);
      expect(isLater(one, null), isTrue);
      expect(isLater(null, one), isFalse);
    },
  );
}
