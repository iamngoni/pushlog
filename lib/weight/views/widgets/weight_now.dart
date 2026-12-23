//
//  pushlog
//  weight_now.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/weight/models/data/weight_entry.dart';
import 'package:pushlog/weight/models/data/weight_settings.dart';
import 'package:pushlog/weight/models/weight_math.dart';
import 'package:pushlog/weight/views/widgets/weight_words.dart';

/// The latest weigh-in, and which way it is going.
class WeightNow extends StatelessWidget {
  const WeightNow({
    required this.entries,
    required this.unit,
    required this.day,
    super.key,
  });

  final List<WeightEntry> entries;
  final WeightUnit unit;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final latest = entries.lastOrNull;
    if (latest == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.weightNone, style: AppType.lead(theme.ink)),
          const SizedBox(height: 4),
          Text(l10n.weightNoneHelp, style: AppType.body(theme.ink2)),
        ],
      );
    }
    final change = changeOver28Days(entries, asOf: day);
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.bottomLeft,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  BigNumber(
                    gramsToDisplay(latest.weightGrams, unit).toStringAsFixed(1),
                    size: 124,
                    spacing: -2,
                    color: theme.ink,
                  ),
                  const SizedBox(width: 9),
                  BigNumber(
                    unit == WeightUnit.kg ? l10n.kg : l10n.lb,
                    size: 44,
                    color: theme.ink2,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                change == null
                    ? entries.length == 1
                          ? l10n.weightFirst
                          : ''
                    : weightChangeWords(change, unit, l10n),
                style: AppType.row(theme.ink, weight: FontWeight.w600),
              ),
              if (change != null)
                Text(l10n.weightInDays, style: AppType.meta(theme.ink2)),
            ],
          ),
        ],
      ),
    );
  }
}
