//
//  pushlog
//  rep_lane_geometry_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/core/views/widgets/rep_lane_geometry.dart';

void main() {
  RepLaneGeometry lane({
    required List<int> sets,
    int toGo = 0,
    double width = 300,
    bool isFullWidth = true,
  }) => RepLaneGeometry.of(
    width: width,
    sets: sets,
    toGo: toGo,
    pitch: 6,
    markWidth: 3,
    side: 8,
    setGap: 4,
    isFullWidth: isFullWidth,
  );

  test('a lane with nothing on it is all track', () {
    final empty = lane(sets: const []);
    expect(empty.fillWidth, 0);
    expect(empty.trackWidth, 300);
  });

  test('a finished lane ends where its reps do', () {
    final done = lane(sets: const [10], isFullWidth: false);
    // Ten marks six apart, with a margin on both sides.
    expect(done.fillWidth, 8 + 9 * 6 + 3 + 8);
    expect(done.trackWidth, 0);
  });

  test('colour stops between the last rep done and the first to go', () {
    final part = lane(sets: const [4], toGo: 6);
    final last = 8 + part.marks.xOf(3) + part.marks.markWidth;
    final next = 8 + part.marks.xOf(4);
    expect(part.fillWidth, greaterThan(last));
    expect(part.fillWidth, lessThan(next));
  });

  Glados3(
    any.listWithLengthInRange(0, 5, any.intInRange(0, 60)),
    any.intInRange(0, 60),
    any.doubleInRange(120, 700),
  ).test('reps never leave the lane, however many there are', (
    sets,
    toGo,
    width,
  ) {
    final geometry = lane(sets: sets, toGo: toGo, width: width);
    expect(geometry.fillWidth, inInclusiveRange(0, width));
    expect(geometry.trackWidth, greaterThanOrEqualTo(geometry.fillWidth));
    expect(8 + geometry.marks.width, lessThanOrEqualTo(width + 0.001));
  });

  Glados2(any.intInRange(0, 60), any.intInRange(1, 60)).test(
    'one more rep never makes the colour shorter',
    (done, toGo) {
      final before = lane(sets: [done], toGo: toGo);
      final after = lane(sets: [done + 1], toGo: toGo - 1);
      expect(
        after.fillWidth,
        greaterThanOrEqualTo(before.fillWidth - 0.001),
      );
    },
  );
}
