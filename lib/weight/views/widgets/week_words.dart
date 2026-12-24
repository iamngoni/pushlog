//
//  pushlog
//  week_words.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/weight/models/data/weight_settings.dart';
import 'package:pushlog/weight/models/weight_math.dart';
import 'package:pushlog/weight/models/weight_week.dart';

/// The one week someone has their finger on.
class WeekWords extends StatelessWidget {
  const WeekWords({required this.week, required this.unit, super.key});

  final WeightWeek week;
  final WeightUnit unit;

  static String titleOf(WeightWeek week, AppLocalizations l10n) =>
      l10n.weightWeek(formatShortDay(week.start));

  static String factsOf(
    WeightWeek week,
    WeightUnit unit,
    AppLocalizations l10n,
  ) {
    final grams = week.grams;
    return grams == null
        ? l10n.weightWeekNoWeight(week.reps)
        : l10n.weightWeekHelp(formatWeight(grams, unit), week.reps);
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titleOf(week, l10n), style: AppType.section(theme.ink)),
        const SizedBox(height: 2),
        Text(factsOf(week, unit, l10n), style: AppType.meta(theme.ink2)),
      ],
    );
  }
}
