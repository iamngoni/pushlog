//
//  pushlog
//  week_lane.dart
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

/// One day of this week, or the next one to come.
class WeekLane extends StatelessWidget {
  const WeekLane({
    required this.day,
    required this.marks,
    required this.reps,
    required this.pitch,
    this.toGo = 0,
    super.key,
  });

  final DateTime day;
  final List<RepMark> marks;
  final int reps;

  /// Set by the longest day shown, so the lanes can be compared.
  final double pitch;

  /// Reps the day will ask for, when it has not come yet.
  final int toGo;

  static const double height = 54;
  static const double labelWidth = 42;
  static const double numberWidth = 46;
  static const double widestPitch = 6.2;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final isAhead = toGo > 0;
    final number = isAhead ? toGo : reps;
    return Semantics(
      container: true,
      label: '${formatDay(day)}, ${context.l10n.addByHandValue(number)}',
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            SizedBox(
              width: labelWidth,
              child: Text(
                formatWeekday(day),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.visible,
                textScaler: MediaQuery.textScalerOf(
                  context,
                ).clamp(maxScaleFactor: 1.1),
                style: AppType.meta(theme.ink2),
              ),
            ),
            Expanded(
              child: RepLane(
                sets: [marks],
                toGo: toGo,
                height: height,
                pitch: pitch,
                markWidth: pitch / 2,
                side: 5,
                top: 9,
                radius: AppRadius.laneMedium,
                flatHeight: 0.55,
                tickHeight: 4,
                isFullWidth: false,
              ),
            ),
            SizedBox(
              width: numberWidth,
              child: Align(
                alignment: Alignment.centerRight,
                child: BigNumber(
                  '$number',
                  size: 25,
                  color: isAhead ? theme.ink2 : theme.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
