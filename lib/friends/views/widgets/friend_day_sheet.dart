//
//  pushlog
//  friend_day_sheet.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/ledger_row.dart';
import 'package:pushlog/core/views/widgets/lock_note.dart';
import 'package:pushlog/core/views/widgets/stat_row.dart';
import 'package:pushlog/history/views/widgets/day_total.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/live/views/widgets/effort_picker.dart';
import 'package:pushlog/workout/models/data/day_log.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';

/// A friend's day, set by set, with everything friends share and nothing
/// they do not.
class FriendDaySheet extends StatelessWidget {
  const FriendDaySheet({required this.log, super.key});

  final DayLog log;

  String detailFor(BuildContext context, WorkoutSession session) {
    final l10n = context.l10n;
    final length = session.duration;
    final effort = session.effortScore;
    return [
      formatClock(context, session.date),
      if (length != null && length > Duration.zero)
        formatExactLength(length, l10n),
      if (effort != null) EffortPicker.wordFor(effort, l10n),
    ].join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final each = log.timePerRep;
    final stats = [
      if (each != null)
        (value: l10n.secondsLong(formatSeconds(each)), label: l10n.statEachRep),
      if (log.heartRate != null)
        (value: '${log.heartRate}', label: l10n.statHeartRate),
      if (log.calories != null)
        (value: '${log.calories}', label: l10n.statKcal),
      if (each != null)
        (value: '${log.repsByHand}', label: l10n.statAddedByHand),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppLayout.side,
        6,
        AppLayout.side,
        14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DayTotal(day: log.date, log: log, reps: log.reps),
          const SizedBox(height: 16),
          ColoredBox(color: theme.line, child: const SizedBox(height: 1)),
          for (final (index, session) in log.sessions.indexed)
            LedgerRow(
              label: l10n.setLane(index + 1),
              detail: detailFor(context, session),
              value: l10n.addByHandValue(session.reps),
            ),
          if (stats.isNotEmpty) ...[
            const SizedBox(height: 22),
            StatRow(stats: stats),
          ],
          const SizedBox(height: 18),
          LockNote(l10n.friendDayPrivate),
        ],
      ),
    );
  }
}
