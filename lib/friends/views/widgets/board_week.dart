//
//  pushlog
//  board_week.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/whole_words.dart';
import 'package:pushlog/friends/models/friend_profile.dart';
import 'package:pushlog/friends/models/race.dart';
import 'package:pushlog/friends/views/widgets/board_week_row.dart';
import 'package:pushlog/friends/views/widgets/board_words.dart';
import 'package:pushlog/l10n/l10n.dart';

/// The longer race: this week, and everything so far.
class BoardWeek extends StatelessWidget {
  const BoardWeek({required this.race, required this.onOpen, super.key});

  /// Sorted by the week.
  final Race race;
  final ValueChanged<FriendProfile> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final runners = race.runners;
    final bestWeek = runners.map((one) => one.weekCount).reduce(math.max);
    final bestTotal = runners.map((one) => one.totalAllTime).reduce(math.max);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.only(top: 24, bottom: 4),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: theme.line)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: WholeWords(
                    race.weekLeader(l10n),
                    style: AppType.section(theme.ink),
                  ),
                ),
              ),
              SizedBox(
                width: BoardWeekRow.weekWidth,
                child: Text(
                  l10n.columnWeek,
                  textAlign: TextAlign.end,
                  style: AppType.note(theme.ink2),
                ),
              ),
              SizedBox(
                width: BoardWeekRow.totalWidth,
                child: Text(
                  l10n.columnAllTime,
                  textAlign: TextAlign.end,
                  style: AppType.note(theme.ink2),
                ),
              ),
            ],
          ),
        ),
        for (final (index, runner) in runners.indexed)
          BoardWeekRow(
            key: ValueKey(runner.uid),
            runner: runner,
            leadsWeek: bestWeek > 0 && runner.weekCount == bestWeek,
            leadsTotal: bestTotal > 0 && runner.totalAllTime == bestTotal,
            hasRule: index < runners.length - 1,
            onTap: runner.isMe ? null : () => onOpen(runner),
          ),
      ],
    );
  }
}
