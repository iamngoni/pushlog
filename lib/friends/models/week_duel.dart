//
//  pushlog
//  week_duel.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pushlog/core/utils/calendar.dart';

part 'week_duel.freezed.dart';

/// Two people's days side by side, from Monday to today. Whoever did more
/// on a day takes it.
@freezed
abstract class WeekDuel with _$WeekDuel {
  const factory WeekDuel({
    required List<({DateTime day, int mine, int theirs})> days,
  }) = _WeekDuel;

  const WeekDuel._();

  factory WeekDuel.upTo(
    DateTime day, {
    required Map<String, int> mine,
    required Map<String, int> theirs,
  }) {
    final monday = mondayOf(dateOnly(day));
    return WeekDuel(
      days: [
        for (var index = 0; index < day.weekday; index++)
          (
            day: addDays(monday, index),
            mine: mine[dayKeyOf(addDays(monday, index))] ?? 0,
            theirs: theirs[dayKeyOf(addDays(monday, index))] ?? 0,
          ),
      ],
    );
  }

  int get mine => days.where((day) => day.mine > day.theirs).length;

  int get theirs => days.where((day) => day.theirs > day.mine).length;

  bool get hasStarted => days.any((day) => day.mine > 0 || day.theirs > 0);

  bool get isTodayMine => days.last.mine > days.last.theirs;

  /// What winning today would take, when it would change who leads the week.
  ({int reps, bool isAhead})? get swing {
    if (mine > theirs || isTodayMine) return null;
    final today = days.last;
    final wins = mine + 1;
    final losses = theirs - (today.theirs > today.mine ? 1 : 0);
    if (wins < losses) return null;
    return (reps: today.theirs - today.mine + 1, isAhead: wins > losses);
  }
}
