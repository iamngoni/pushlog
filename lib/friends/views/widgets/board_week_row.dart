//
//  pushlog
//  board_week_row.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';
import 'package:pushlog/core/views/widgets/portrait.dart';
import 'package:pushlog/core/views/widgets/press_feedback.dart';
import 'package:pushlog/friends/models/friend_profile.dart';
import 'package:pushlog/l10n/l10n.dart';

/// One person's week and total. The best of each column is in full ink.
class BoardWeekRow extends StatelessWidget {
  const BoardWeekRow({
    required this.runner,
    required this.leadsWeek,
    required this.leadsTotal,
    required this.hasRule,
    required this.onTap,
    super.key,
  });

  final FriendProfile runner;
  final bool leadsWeek;
  final bool leadsTotal;
  final bool hasRule;
  final VoidCallback? onTap;

  static const double weekWidth = 68;
  static const double totalWidth = 84;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final name = runner.isMe ? l10n.raceMe : runner.label;

    Widget number(int value, double width, {required bool isBest}) => SizedBox(
      width: width,
      child: Align(
        alignment: Alignment.centerRight,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: BigNumber(
            formatCount(value),
            size: 24,
            color: isBest ? theme.ink : theme.ink2,
          ),
        ),
      ),
    );

    final row = Container(
      constraints: const BoxConstraints(minHeight: AppLayout.minTapTarget),
      decoration: BoxDecoration(
        border: hasRule ? Border(bottom: BorderSide(color: theme.line)) : null,
      ),
      child: Row(
        children: [
          Portrait(
            initials: runner.initials,
            photoUrl: runner.photoUrl,
            size: 26,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppType.row(theme.ink),
            ),
          ),
          number(runner.weekCount, weekWidth, isBest: leadsWeek),
          number(runner.totalAllTime, totalWidth, isBest: leadsTotal),
        ],
      ),
    );
    final spoken = l10n.weekRowSpoken(
      name,
      formatCount(runner.weekCount),
      formatCount(runner.totalAllTime),
    );
    final open = onTap;
    return open == null
        ? Semantics(label: spoken, excludeSemantics: true, child: row)
        : PressFeedback(
            onTap: open,
            scale: 0.99,
            semanticLabel: spoken,
            child: row,
          );
  }
}
