//
//  pushlog
//  today_header.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/fitting_text.dart';
import 'package:pushlog/core/views/widgets/press_feedback.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/training/models/training_plan.dart';

/// Which day it is, and how far into the plan.
class TodayHeader extends StatelessWidget {
  const TodayHeader({
    required this.day,
    required this.plan,
    required this.onOpenPlan,
    super.key,
  });

  final DateTime day;
  final TrainingPlan? plan;
  final VoidCallback onOpenPlan;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final current = plan;
    final week = current == null
        ? null
        : current.isFinished(day)
        ? l10n.yourPlan
        : l10n.weekOf(
            current.weekIndexFor(day) + 1,
            current.profile.durationWeeks,
          );

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppLayout.minTapTarget),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: FittingText(
                [formatDay(day), formatDayBrief(day)],
                style: AppType.section(theme.ink),
              ),
            ),
          ),
          if (week != null)
            PressFeedback(
              onTap: onOpenPlan,
              semanticLabel: '$week. ${l10n.openPlan}',
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppLayout.minTapTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Row(
                    children: [
                      Text(week, style: AppType.meta(theme.ink2)),
                      const SizedBox(width: 7),
                      Icon(AppIcons.right, size: 14, color: theme.ink2),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
