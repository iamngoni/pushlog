//
//  pushlog
//  plan_week_row.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/training/models/plan_week.dart';
import 'package:pushlog/training/views/widgets/plan_lane.dart';
import 'package:pushlog/training/views/widgets/session_squares.dart';

/// A week of the plan on one line: its number, one of its sessions, how many
/// were done, and what each one asks for.
class PlanWeekRow extends StatelessWidget {
  const PlanWeekRow({
    required this.week,
    required this.height,
    required this.pitch,
    this.isStart = false,
    super.key,
  });

  final PlanWeek week;
  final double height;
  final double pitch;
  final bool isStart;

  static const double numberWidth = 26;
  static const double squaresGap = 9;
  static const double flagWidth = 24;

  static TextStyle timesStyle(Color color, {bool isBig = false}) =>
      AppType.number(isBig ? 24 : 17, color: color, height: 1);

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final isNow = week.isNow;
    final stands = isNow || isStart;
    final ink = stands ? theme.ink : theme.ink2;
    return Semantics(
      container: true,
      label: [
        l10n.planWeekSpoken(
          week.number,
          l10n.setsOf(week.sets, week.repsPerSet),
        ),
        if (week.hasStarted)
          l10n.planWeekDone(week.sessionsDone, week.sessions.length),
        if (week.isTest) l10n.planWeekTest,
      ].join('. '),
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            SizedBox(
              width: numberWidth,
              child: Text(
                '${week.number}',
                textScaler: TextScaler.noScaling,
                style: timesStyle(ink, isBig: isNow),
              ),
            ),
            PlanLane(
              week: week,
              height: height,
              pitch: pitch,
              isStart: isStart,
              radius: isNow
                  ? AppRadius.laneMedium
                  : isStart || height > 24
                  ? AppRadius.laneSmall
                  : AppRadius.laneTiny,
            ),
            if (week.hasStarted) ...[
              const SizedBox(width: squaresGap),
              SessionSquares(week.sessions),
            ],
            const Spacer(),
            if (week.isTest) Icon(AppIcons.flag, size: 14, color: theme.ink),
            const SizedBox(width: 10),
            Text(
              l10n.planTimes(week.sets, week.repsPerSet),
              textScaler: TextScaler.noScaling,
              style: timesStyle(ink, isBig: isNow),
            ),
          ],
        ),
      ),
    );
  }
}
