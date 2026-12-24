//
//  pushlog
//  week_duel_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/friends/models/week_duel.dart';

import '../../support/generators.dart';

void main() {
  // A Wednesday.
  final today = DateTime(2026, 12, 23);

  WeekDuel duel(List<int> mine, List<int> theirs, {DateTime? on}) {
    final day = on ?? today;
    final monday = mondayOf(day);
    Map<String, int> byDay(List<int> reps) => {
      for (final (index, count) in reps.indexed)
        dayKeyOf(addDays(monday, index)): count,
    };
    return WeekDuel.upTo(day, mine: byDay(mine), theirs: byDay(theirs));
  }

  test('whoever did more on a day takes it', () {
    final week = duel([39, 0, 32], [32, 40, 44]);
    expect(week.mine, 1);
    expect(week.theirs, 2);
    expect(week.isTodayMine, isFalse);
    // Winning today would turn 1 to 2 into 2 to 1.
    expect(week.swing, (reps: 13, isAhead: true));
  });

  test('a day nobody trained belongs to nobody', () {
    final week = duel([0, 0, 0], [0, 0, 0]);
    expect(week.hasStarted, isFalse);
    expect(week.mine, 0);
    expect(week.theirs, 0);
  });

  test('says nothing when winning today changes nothing', () {
    expect(duel([50, 50, 0], [0, 0, 10]).swing, isNull);
    expect(duel([0, 0, 50], [10, 10, 10]).swing, isNull);
  });

  final week = any.listWithLengthInRange(7, 8, any.intInRange(0, 60));

  Glados3(any.day, week, week).test(
    'the reps it asks for are exactly enough to do what it says',
    (day, mine, theirs) {
      final before = duel(mine, theirs, on: day);
      expect(before.days, hasLength(day.weekday));
      final swing = before.swing;
      if (swing == null) return;

      WeekDuel after(int reps) => duel(
        [
          for (final (index, count) in mine.indexed)
            index == day.weekday - 1 ? count + reps : count,
        ],
        theirs,
        on: day,
      );
      expect(before.mine, lessThanOrEqualTo(before.theirs));
      expect(after(swing.reps).isTodayMine, isTrue);
      expect(after(swing.reps - 1).isTodayMine, isFalse);
      expect(
        after(swing.reps).mine.compareTo(after(swing.reps).theirs),
        swing.isAhead ? 1 : 0,
      );
    },
  );
}
