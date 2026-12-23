//
//  pushlog
//  friend_session_row.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';
import 'package:pushlog/core/views/widgets/press_feedback.dart';
import 'package:pushlog/friends/views/widgets/session_words.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/workout/models/data/day_log.dart';

/// One of a friend's days, and how it was split into sets.
class FriendSessionRow extends StatelessWidget {
  const FriendSessionRow({
    required this.log,
    required this.today,
    required this.onTap,
    super.key,
  });

  final DayLog log;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final title = sessionTitle(context, log, today);
    final sets = sessionSets(log, l10n);
    return PressFeedback(
      onTap: onTap,
      scale: 0.99,
      semanticLabel: '$title. ${l10n.addByHandValue(log.reps)}. $sets',
      child: Container(
        constraints: const BoxConstraints(minHeight: 58),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: theme.line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppType.row(theme.ink)),
                  Text(sets, style: AppType.detail(theme.ink2)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            BigNumber(formatCount(log.reps), size: 28, color: theme.ink),
            const SizedBox(width: 10),
            Icon(AppIcons.right, size: 14, color: theme.ink3),
          ],
        ),
      ),
    );
  }
}
