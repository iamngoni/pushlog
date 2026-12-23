//
//  pushlog
//  workout_session_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';

import '../../support/generators.dart';

void main() {
  final at = DateTime(2026, 12, 23, 7);

  test('a set from before depth was saved still says who counted it', () {
    final session = WorkoutSession(
      id: 'old',
      date: at,
      reps: 12,
      source: WorkoutSource.live,
      manualAdjustments: 2,
    );
    expect(session.marks.take(10), everyElement(RepMark.counted));
    expect(session.marks.skip(10), everyElement(RepMark.byHand));
    expect(session.repsByHand, 2);
    expect(session.averageDepth, isNull);
  });

  test('once in the health app, always in the health app', () {
    final session = WorkoutSession(
      id: 'a',
      date: at,
      reps: 10,
      source: WorkoutSource.live,
      isInHealth: true,
    );
    final corrected = session
        .copyWith(isInHealth: false)
        .corrected(reps: 12, at: at);
    expect(session.newerOf(corrected).reps, 12);
    expect(session.newerOf(corrected).isInHealth, isTrue);
    expect(corrected.newerOf(session).isInHealth, isTrue);
  });

  test('an older version of the app cannot take the depths away', () {
    final full = WorkoutSession(
      id: 'a',
      date: at,
      reps: 1,
      source: WorkoutSource.live,
      repMarks: [RepMark.measured(depth: 90)],
    );
    final without = WorkoutSession(
      id: 'a',
      date: at,
      reps: 1,
      source: WorkoutSource.live,
    );
    expect(full.newerOf(without), full);
    expect(without.newerOf(full), full);
  });

  Glados(any.session).test('there is exactly one mark for every rep', (
    session,
  ) {
    expect(session.marks, hasLength(session.reps));
    expect(session.repsByHand, inInclusiveRange(0, session.reps));
    final depth = session.averageDepth;
    if (depth != null) {
      expect(depth, inInclusiveRange(RepMark.shallowest, RepMark.deepest));
    }
  });

  Glados(any.session).test('nothing is lost by saving a set', (session) {
    final restored = WorkoutSession.fromJson(session.toJson());
    expect(restored.marks, session.marks);
    expect(
      restored.copyWith(repMarks: session.repMarks),
      session,
    );
    expect(WorkoutSession.fromJson(restored.toJson()), restored);
  });

  Glados3(any.session, any.intInRange(1, 80), any.intInRange(1, 80)).test(
    'the last correction wins, whichever phone syncs first',
    (session, first, second) {
      final a = session.corrected(reps: first, at: at);
      final b = session.corrected(
        reps: second,
        at: at.add(const Duration(minutes: 1)),
      );
      expect(a.marks, hasLength(first));
      expect(a.newerOf(b), b);
      expect(b.newerOf(a), b);
      expect(session.newerOf(b), b);
      expect(b.newerOf(session), b);
      // What was seen is kept. Only the end of the set changes.
      final kept = first < session.repMarks.length
          ? first
          : session.repMarks.length;
      expect(a.repMarks, session.repMarks.take(kept));
    },
  );
}
