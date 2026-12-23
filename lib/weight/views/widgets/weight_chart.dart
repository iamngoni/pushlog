//
//  pushlog
//  weight_chart.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_haptics.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/weight/models/data/weight_settings.dart';
import 'package:pushlog/weight/models/weight_week.dart';
import 'package:pushlog/weight/views/widgets/week_words.dart';
import 'package:pushlog/weight/views/widgets/weight_chart_geometry.dart';
import 'package:pushlog/weight/views/widgets/weight_chart_painter.dart';

/// A line of weigh-ins over bars of reps, one column a week.
///
/// Tap a week to read it. Nine weeks fill the width; a longer history
/// scrolls sideways.
class WeightChart extends StatelessWidget {
  const WeightChart({
    required this.weeks,
    required this.unit,
    required this.picked,
    required this.onPick,
    super.key,
  });

  /// Oldest first, ending with this week.
  final List<WeightWeek> weeks;
  final WeightUnit unit;
  final WeightWeek? picked;
  final ValueChanged<WeightWeek> onPick;

  bool get isScrollable => weeks.length > WeightWeek.fewest;

  void pickAt(double x, WeightChartGeometry geometry) {
    AppHaptics.tick();
    onPick(weeks[geometry.indexAt(x)]);
  }

  void slideTo(double x, WeightChartGeometry geometry) {
    final week = weeks[geometry.indexAt(x)];
    if (week == picked) return;
    AppHaptics.tick();
    onPick(week);
  }

  /// The week being read out: the one picked, or the latest.
  WeightWeek get read => picked ?? weeks.last;

  WeightWeek weekBeside(int by) =>
      weeks[(weeks.indexOf(read) + by).clamp(0, weeks.length - 1)];

  String spokenFor(WeightWeek week, AppLocalizations l10n) =>
      '${WeekWords.titleOf(week, l10n)}. '
      '${WeekWords.factsOf(week, unit, l10n)}';

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    return Semantics(
      container: true,
      label: l10n.weightChartSpoken,
      value: spokenFor(read, l10n),
      increasedValue: spokenFor(weekBeside(1), l10n),
      decreasedValue: spokenFor(weekBeside(-1), l10n),
      onIncrease: () => onPick(weekBeside(1)),
      onDecrease: () => onPick(weekBeside(-1)),
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final geometry = WeightChartGeometry(
            weeks: weeks,
            // A sliver of the next column says there is more to see.
            pitch: isScrollable
                ? width / (WeightWeek.fewest - 0.4)
                : width / weeks.length,
          );
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            physics: isScrollable ? null : const NeverScrollableScrollPhysics(),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapUp: (details) => pickAt(details.localPosition.dx, geometry),
              onHorizontalDragUpdate: isScrollable
                  ? null
                  : (details) => slideTo(details.localPosition.dx, geometry),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: weeks.indexOf(read).toDouble()),
                duration: AppMotion.duration(context, AppMotion.fast),
                curve: AppMotion.settle,
                builder: (context, band, _) => CustomPaint(
                  size: Size(
                    math.max(width, geometry.width),
                    WeightChartGeometry.height,
                  ),
                  painter: WeightChartPainter(
                    geometry: geometry,
                    unit: unit,
                    theme: theme,
                    band: band,
                    marked: weeks.indexOf(read),
                    isPicked: picked != null,
                    textScaler: MediaQuery.textScalerOf(
                      context,
                    ).clamp(maxScaleFactor: 1.1),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
