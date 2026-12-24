//
//  pushlog
//  set_lane_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/today/models/set_lane.dart';
import 'package:pushlog/workout/models/data/day_log.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';

import '../../support/generators.dart';

void main() {
  final day = DateTime(2026, 12, 23);

  test('twenty reps in one go finish a set and start the next', () {
    final at = day.add(const Duration(hours: 7));
    final lanes = SetLane.pour(
      DayLog(
        date: day,
        sessions: [
          WorkoutSession(
            id: 'one-go',
            date: at,
            reps: 20,
            source: WorkoutSource.manual,
          ),
        ],
      ),
      sets: 3,
      repsPerSet: 14,
    );
    expect([for (final lane in lanes) lane.done.length], [14, 6, 0]);
    expect([for (final lane in lanes) lane.finishedAt], [at, null, null]);
    expect(lanes[1].left, 8);
    expect(lanes[1].marks, hasLength(14));
    expect(lanes[1].marks.last, RepMark.toGo);
  });

  Glados3(
    any.sessions,
    any.intInRange(1, 7),
    any.intInRange(1, 30),
  ).test('no rep is lost, repeated or moved out of order', (
    sessions,
    sets,
    repsPerSet,
  ) {
    final log = DayLog(date: day, sessions: sessions);
    final lanes = SetLane.pour(log, sets: sets, repsPerSet: repsPerSet);
    final extras = SetLane.extras(log, sets: sets, repsPerSet: repsPerSet);

    expect([for (final lane in lanes) ...lane.done, ...extras], log.marks);
    expect(lanes, hasLength(sets));
    var isFilling = true;
    for (final lane in lanes) {
      expect(lane.done.length, lessThanOrEqualTo(lane.target));
      expect(lane.marks, hasLength(repsPerSet));
      expect(lane.finishedAt == null, !lane.isDone);
      // A set only starts once the one before it is full.
      if (!isFilling) expect(lane.isStarted, isFalse);
      isFilling = isFilling && lane.isDone;
    }
    if (extras.isNotEmpty) expect(lanes.last.isDone, isTrue);
  });
}
