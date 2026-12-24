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
import 'package:pushlog/history/views/widgets/day_total.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/workout/models/data/day_log.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';

/// A friend's day, set by set: when, how many, and how they were counted.
class FriendDaySheet extends StatelessWidget {
  const FriendDaySheet({required this.log, super.key});

  final DayLog log;

  String detailFor(BuildContext context, WorkoutSession session) {
    final l10n = context.l10n;
    final time = formatClock(context, session.date);
    if (session.source == WorkoutSource.manual) return l10n.friendSetHand(time);
    final byHand = session.repsByHand;
    return byHand == 0
        ? l10n.friendSetCamera(time)
        : l10n.friendSetMixed(time, byHand);
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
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
          const SizedBox(height: 18),
          LockNote(l10n.friendDayPrivate),
        ],
      ),
    );
  }
}
