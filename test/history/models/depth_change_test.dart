//
//  pushlog
//  depth_change_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/history/models/depth_change.dart';
import 'package:pushlog/workout/models/data/day_log.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';

void main() {
  final day = DateTime(2026, 12, 23, 7);

  WorkoutSession set(List<int> depths, {int minute = 0}) => WorkoutSession(
    id: 'set-$minute',
    date: day.add(Duration(minutes: minute)),
    reps: depths.length,
    source: WorkoutSource.live,
    repMarks: [for (final depth in depths) RepMark.measured(depth: depth)],
  );

  DayLog log(List<WorkoutSession> sessions) =>
      DayLog(date: day, sessions: sessions);

  test('points at the set that got shallower', () {
    final change = DepthChange.of(
      log([
        set([90, 90, 89, 90, 88, 90, 89, 90]),
        set([96, 95, 93, 90, 86, 82, 79, 78], minute: 5),
      ]),
    )!;
    expect(change.set, 2);
    expect(change.from, 96);
    expect(change.to, 79);
    expect(change.isShallower, isTrue);
    expect(change.isSteady, isFalse);
  });

  test('says nothing about a day it cannot see', () {
    expect(DepthChange.of(log([])), isNull);
    expect(
      DepthChange.of(
        log([
          set([90, 60, 50]),
        ]),
      ),
      isNull,
    );
    expect(
      DepthChange.of(
        log([
          WorkoutSession(
            id: 'by-hand',
            date: day,
            reps: 30,
            source: WorkoutSource.manual,
          ),
        ]),
      ),
      isNull,
    );
  });

  final depths = any.listWithLengthInRange(5, 40, any.intInRange(45, 101));

  Glados(depths).test('doing the same reps backwards turns it around', (reps) {
    final forwards = DepthChange.of(log([set(reps)]))!;
    final backwards = DepthChange.of(log([set(reps.reversed.toList())]))!;
    expect(backwards.drop, -forwards.drop);
    expect(forwards.isShallower && forwards.isSteady, isFalse);
  });

  Glados2(depths, depths).test('reports whichever set changed the most', (
    first,
    second,
  ) {
    final both = DepthChange.of(log([set(first), set(second, minute: 5)]))!;
    final alone = [
      DepthChange.of(log([set(first)]))!.drop,
      DepthChange.of(log([set(second)]))!.drop,
    ];
    expect(both.drop, alone.reduce((a, b) => a > b ? a : b));
  });
}
