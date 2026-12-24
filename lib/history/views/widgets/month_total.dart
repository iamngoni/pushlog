//
//  pushlog
//  month_total.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';
import 'package:pushlog/history/models/month_summary.dart';
import 'package:pushlog/l10n/l10n.dart';

/// A month in one number and two facts.
class MonthTotal extends StatelessWidget {
  const MonthTotal({
    required this.summary,
    required this.isThisMonth,
    required this.hasHistory,
    super.key,
  });

  final MonthSummary summary;
  final bool isThisMonth;

  /// False for someone who has never logged a rep.
  final bool hasHistory;

  /// How much of the row the number can have before it gets smaller.
  static const double mostOfRow = 0.55;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;

    if (summary.reps == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            !hasHistory
                ? l10n.historyEmptyTitle
                : isThisMonth
                ? l10n.historyMonthEmpty
                : l10n.historyMonthEmptyPast,
            style: AppType.lead(theme.ink),
          ),
          if (!hasHistory) ...[
            const SizedBox(height: 4),
            Text(l10n.historyEmptyHelp, style: AppType.body(theme.ink2)),
          ],
          const SizedBox(height: 6),
        ],
      );
    }
    return MergeSemantics(
      child: LayoutBuilder(
        builder: (context, room) => Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: room.maxWidth * mostOfRow),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomLeft,
                child: BigNumber(
                  formatCount(summary.reps),
                  size: 92,
                  spacing: -1.6,
                  color: theme.ink,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.historyRepsOnDays(summary.reps, summary.daysTrained),
                    style: AppType.row(theme.ink, weight: FontWeight.w600),
                  ),
                  Text(
                    l10n.historyBestAverage(
                      formatCount(summary.best),
                      formatCount(summary.average),
                    ),
                    style: AppType.detail(theme.ink2),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
