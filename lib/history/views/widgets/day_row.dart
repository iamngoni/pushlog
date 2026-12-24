//
//  pushlog
//  day_row.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';
import 'package:pushlog/core/views/widgets/press_feedback.dart';
import 'package:pushlog/core/views/widgets/rep_lane.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// One day someone trained.
class DayRow extends StatelessWidget {
  const DayRow({
    required this.day,
    required this.isToday,
    required this.sets,
    required this.reps,
    required this.toGo,
    required this.pitch,
    required this.onTap,
    super.key,
  });

  final DateTime day;
  final bool isToday;
  final List<List<RepMark>> sets;
  final int reps;

  /// Left of today's plan. Zero for every other day.
  final int toGo;

  /// Shared by the whole month, so a longer lane is always more reps.
  final double pitch;

  final VoidCallback? onTap;

  static const double labelWidth = 62;
  static const double numberWidth = 40;
  static const double widestPitch = 5.55;
  static const double markWidth = 2.7;
  static const double side = 3.5;
  static const double setGap = 5;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final row = SizedBox(
      height: AppLayout.minTapTarget,
      child: Row(
        children: [
          SizedBox(
            width: labelWidth,
            child: Text(
              isToday ? l10n.today : formatDayShort(day),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.visible,
              // The column is as wide as "Wed 26" and no wider.
              textScaler: MediaQuery.textScalerOf(
                context,
              ).clamp(maxScaleFactor: 1.1),
              style: AppType.meta(
                theme.ink,
                weight: isToday ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: RepLane(
              sets: sets,
              toGo: toGo,
              height: 37,
              pitch: pitch,
              markWidth: markWidth * pitch / widestPitch,
              setGap: setGap,
              side: side,
              top: 8,
              radius: AppRadius.laneSmall + 1,
              flatHeight: 0.55,
              isFullWidth: false,
            ),
          ),
          SizedBox(
            width: numberWidth,
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: BigNumber(
                  formatCount(reps),
                  size: 25,
                  color: theme.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
    final spoken = l10n.historyDaySpoken(formatDay(day), reps);
    final open = onTap;
    return open == null
        ? Semantics(label: spoken, excludeSemantics: true, child: row)
        : PressFeedback(
            onTap: open,
            scale: 0.99,
            semanticLabel: spoken,
            child: row,
          );
  }
}
