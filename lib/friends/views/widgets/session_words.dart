//
//  pushlog
//  session_words.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/workout/models/data/day_log.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';

/// `Today, 6:48`
String sessionTitle(BuildContext context, DayLog log, DateTime today) {
  final l10n = context.l10n;
  final day = switch (daysBetween(log.date, today)) {
    <= 0 => l10n.today,
    1 => l10n.yesterday,
    < 7 => formatDayName(log.date),
    _ => formatDay(log.date),
  };
  return l10n.dayAtTime(day, formatClock(context, log.sessions.last.date));
}

/// `16, 15 and 13, camera`
String sessionSets(DayLog log, AppLocalizations l10n) {
  final reps = [for (final session in log.sessions) session.reps];
  final byCamera = log.sessions
      .where((session) => session.source == WorkoutSource.live)
      .length;
  final sets = switch (reps.length) {
    1 => l10n.friendOneSet(reps.single),
    <= 4 => l10n.listAnd(
      reps.take(reps.length - 1).join(', '),
      '${reps.last}',
    ),
    _ => l10n.andMore(reps.take(3).join(', '), reps.length - 3),
  };
  if (byCamera == 0) return l10n.friendSetsHand(sets);
  return byCamera == reps.length
      ? l10n.friendSetsCamera(sets)
      : l10n.friendSetsMixed(sets);
}
