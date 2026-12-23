//
//  pushlog
//  duel_days.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/friends/models/week_duel.dart';
import 'package:pushlog/friends/views/widgets/duel_day_row.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// The week so far, their lane over yours for each day.
class DuelDays extends StatelessWidget {
  const DuelDays({
    required this.duel,
    required this.name,
    required this.marksOn,
    super.key,
  });

  final WeekDuel duel;
  final String name;

  /// Your own marks for a day, as deep as they were.
  final List<RepMark> Function(DateTime day) marksOn;

  @override
  Widget build(BuildContext context) {
    final today = duel.days.last.day;
    final most = duel.days
        .map((day) => math.max(day.mine, day.theirs))
        .reduce(math.max);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.maxWidth -
            DuelDayRow.labelWidth -
            DuelDayRow.numberWidth;
        final pitch = most < 2
            ? DuelDayRow.widestPitch
            : math.min(
                DuelDayRow.widestPitch,
                (width - DuelDayRow.side * 2 - DuelDayRow.markWidth) /
                    (most - 1),
              );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            for (final day in duel.days)
              DuelDayRow(
                day: day.day,
                isToday: isSameDay(day.day, today),
                name: name,
                theirs: day.theirs,
                mine: day.mine,
                myMarks: marksOn(day.day),
                pitch: pitch,
              ),
          ],
        );
      },
    );
  }
}
