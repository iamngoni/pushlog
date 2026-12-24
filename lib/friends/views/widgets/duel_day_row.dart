//
//  pushlog
//  duel_day_row.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';
import 'package:pushlog/core/views/widgets/rep_lane.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// One day, both of you. The bigger number is in full ink.
class DuelDayRow extends StatelessWidget {
  const DuelDayRow({
    required this.day,
    required this.isToday,
    required this.name,
    required this.theirs,
    required this.mine,
    required this.myMarks,
    required this.pitch,
    super.key,
  });

  final DateTime day;
  final bool isToday;
  final String name;
  final int theirs;
  final int mine;
  final List<RepMark> myMarks;
  final double pitch;

  static const double labelWidth = 52;
  static const double numberWidth = 50;
  static const double widestPitch = 6.05;
  static const double markWidth = 2.8;
  static const double side = 4;
  static const double laneHeight = 23;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    return Semantics(
      label: l10n.duelDaySpoken(
        isToday ? l10n.today : formatDay(day),
        name,
        theirs,
        mine,
      ),
      excludeSemantics: true,
      child: Row(
        children: [
          SizedBox(
            width: labelWidth,
            child: Text(
              isToday ? l10n.today : formatWeekday(day),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.visible,
              textScaler: MediaQuery.textScalerOf(
                context,
              ).clamp(maxScaleFactor: 1.05),
              style: AppType.meta(
                isToday ? theme.ink : theme.ink2,
                weight: isToday ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 3,
              children: [
                buildLane(
                  theme,
                  marks: List.filled(theirs, RepMark.counted),
                  isMine: false,
                  isMore: theirs >= mine,
                ),
                buildLane(
                  theme,
                  marks: myMarks,
                  isMine: true,
                  isMore: mine >= theirs,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildLane(
    AppTheme theme, {
    required List<RepMark> marks,
    required bool isMine,
    required bool isMore,
  }) {
    if (marks.isEmpty) {
      return SizedBox(
        height: laneHeight,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: 14,
            height: 3,
            decoration: BoxDecoration(
              color: theme.slotMark,
              borderRadius: BorderRadius.circular(1.5),
            ),
          ),
        ),
      );
    }
    return SizedBox(
      height: laneHeight,
      child: Row(
        children: [
          SizedBox(
            width: (marks.length - 1) * pitch + markWidth + side * 2,
            child: RepLane(
              sets: [marks],
              height: laneHeight,
              pitch: pitch,
              side: side,
              top: 4.5,
              radius: AppRadius.laneTiny,
              flatHeight: 0.72,
              isMine: isMine,
              isFullWidth: false,
            ),
          ),
          const SizedBox(width: 8),
          BigNumber(
            formatCount(marks.length),
            size: 22,
            color: isMore ? theme.ink : theme.ink2,
          ),
        ],
      ),
    );
  }
}
