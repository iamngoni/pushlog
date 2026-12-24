//
//  pushlog
//  day_columns.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_haptics.dart';
import 'package:pushlog/core/views/widgets/notice.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/training/models/plan_draft.dart';
import 'package:pushlog/training/views/widgets/day_column.dart';

/// Picks the days to train on, Monday to Sunday.
class DayColumns extends StatelessWidget {
  const DayColumns({
    required this.weekdays,
    required this.sets,
    required this.repsPerSet,
    required this.onToggle,
    required this.height,
    super.key,
  });

  final List<int> weekdays;
  final int sets;
  final int repsPerSet;
  final ValueChanged<int> onToggle;
  final double height;

  @override
  Widget build(BuildContext context) {
    void toggle(int weekday) {
      if (!weekdays.contains(weekday) &&
          weekdays.length >= PlanDraft.mostDays) {
        AppHaptics.warn();
        Notice.show(context, context.l10n.daysTooMany);
        return;
      }
      onToggle(weekday);
    }

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 5.4,
        children: [
          for (
            var weekday = DateTime.monday;
            weekday <= DateTime.sunday;
            weekday++
          )
            Expanded(
              child: DayColumn(
                weekday: weekday,
                isTraining: weekdays.contains(weekday),
                sets: sets,
                repsPerSet: repsPerSet,
                onTap: () => toggle(weekday),
              ),
            ),
        ],
      ),
    );
  }
}
