//
//  pushlog
//  plan_weeks.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/utils/text_width.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/training/models/plan_week.dart';
import 'package:pushlog/training/views/widgets/plan_lane.dart';
import 'package:pushlog/training/views/widgets/plan_week_row.dart';
import 'package:pushlog/training/views/widgets/session_squares.dart';

/// Every week of a plan, one under the other, all drawn to the same scale.
class PlanWeeks extends StatelessWidget {
  const PlanWeeks({
    required this.weeks,
    this.rowHeight = 23,
    this.marksStart = false,
    super.key,
  });

  final List<PlanWeek> weeks;
  final double rowHeight;

  /// Sets the first week apart as the one a new plan begins with.
  final bool marksStart;

  static const double nowHeight = 58;
  static const double gap = 3;

  /// The space each rep can have so that no week runs into its own number.
  double pitchFor(BuildContext context, double width) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    var pitch = PlanLane.widestPitch;
    for (final week in weeks) {
      final number = textWidth(
        context,
        l10n.planTimes(week.sets, week.repsPerSet),
        PlanWeekRow.timesStyle(theme.ink, isBig: week.isNow),
      );
      final squares = week.hasStarted
          ? PlanWeekRow.squaresGap +
                SessionSquares.widthOf(week.sessions.length)
          : 0.0;
      final room =
          width -
          PlanWeekRow.numberWidth -
          squares -
          (week.isTest ? PlanWeekRow.flagWidth : 10) -
          number -
          6;
      pitch = math.min(pitch, PlanLane.pitchFor(week, room));
    }
    return pitch;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final pitch = pitchFor(context, constraints.maxWidth);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            for (final (index, week) in weeks.indexed)
              PlanWeekRow(
                week: week,
                height: week.isNow ? nowHeight : rowHeight,
                pitch: pitch,
                isStart: marksStart && index == 0,
              ),
          ],
        );
      },
    );
  }
}
