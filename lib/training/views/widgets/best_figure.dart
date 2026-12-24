//
//  pushlog
//  best_figure.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/text_width.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';

/// A number of push-ups as large as the page allows, with what it leads to
/// standing beside it.
class BestFigure extends StatelessWidget {
  const BestFigure({
    required this.reps,
    required this.label,
    required this.value,
    required this.size,
    super.key,
  });

  final int reps;
  final String label;
  final String value;

  /// The largest the number may be. Three digits get less.
  final double size;

  static const double gap = 16;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final labelStyle = AppType.body(theme.ink2);
    final valueStyle = AppType.number(31, color: theme.ink);
    return LayoutBuilder(
      builder: (context, constraints) {
        final beside = math.max(
          textWidth(context, label, labelStyle),
          textWidth(context, value, valueStyle),
        );
        final natural = textWidth(
          context,
          '$reps',
          AppType.number(100, color: theme.ink, spacing: -2),
        );
        final scale = MediaQuery.textScalerOf(context).scale(100) / 100;
        // The number is drawn at its own size whatever the phone's text
        // size is, so take that back out of what was measured.
        final room = constraints.maxWidth - beside - gap;
        final fits = room / (natural / scale) * 100;
        final isStacked = fits < 90;
        final figure = BigNumber(
          '$reps',
          size: isStacked ? size : math.min(size, fits),
          spacing: isStacked ? -5 : -math.min(size, fits) * 0.022,
          color: theme.ink,
        );
        final words = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: labelStyle),
            Text(value, style: valueStyle.copyWith(height: 1.05)),
          ],
        );
        // Very large text leaves no room beside the number.
        if (isStacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(fit: BoxFit.scaleDown, child: figure),
              const SizedBox(height: 10),
              words,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            figure,
            const SizedBox(width: gap),
            Flexible(child: words),
          ],
        );
      },
    );
  }
}
