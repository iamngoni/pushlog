//
//  pushlog
//  pattern_words.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/weight/models/weight_pattern.dart';

/// What the chart adds up to, without claiming more than it shows.
class PatternWords extends StatelessWidget {
  const PatternWords({required this.pattern, super.key});

  final WeightPattern pattern;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final coefficient = pattern.coefficient;
    final value = (coefficient ?? 0)
        .toStringAsFixed(2)
        .replaceFirst('-0.00', '0.00')
        .replaceFirst('-', '−');
    final (title, detail) = coefficient == null
        ? (
            l10n.weightPatternSoon,
            l10n.weightPatternSoonHelp(pattern.weeks),
          )
        : pattern.weighsLess || pattern.weighsMore
        ? (
            pattern.weighsLess ? l10n.weightLess : l10n.weightMore,
            l10n.weightPatternHelp(pattern.weeks, value),
          )
        : (
            l10n.weightNoPattern,
            l10n.weightNoPatternHelp(pattern.weeks, value),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppType.section(theme.ink)),
        const SizedBox(height: 2),
        Text(detail, style: AppType.meta(theme.ink2)),
      ],
    );
  }
}
