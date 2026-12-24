//
//  pushlog
//  days_step.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/page_body.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/training/models/plan_draft.dart';
import 'package:pushlog/training/views/widgets/day_columns.dart';
import 'package:pushlog/training/views/widgets/reminder_block.dart';

/// Step two: which days, and whether to be reminded on them.
class DaysStep extends StatelessWidget {
  const DaysStep({required this.draft, required this.onChanged, super.key});

  final PlanDraft draft;
  final ValueChanged<PlanDraft> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final week = draft.toPlan(DateTime.now()).weekAt(0);
    final days = draft.weekdays.length;
    return LayoutBuilder(
      builder: (context, constraints) => PageBody(
        top: 16,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.daysTitle,
              style: AppType.number(42, color: theme.ink, height: 1.02),
            ),
          ),
          const SizedBox(height: 6),
          Text(l10n.daysHelp, style: AppType.body(theme.ink2)),
          const SizedBox(height: 23),
          DayColumns(
            weekdays: draft.weekdays,
            sets: week.sets,
            repsPerSet: week.repsPerSet,
            height: (constraints.maxHeight - 290).clamp(210, 344),
            onToggle: (weekday) => onChanged(draft.withDay(weekday)),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  draft.hasEnoughDays ? l10n.daysAWeek(days) : l10n.daysTooFew,
                  style: AppType.row(theme.ink, weight: FontWeight.w600),
                ),
              ),
              if (draft.hasEnoughDays)
                Text(
                  l10n.repsInWeekOne(
                    formatCount(days * week.sets * week.repsPerSet),
                  ),
                  style: AppType.meta(theme.ink2),
                ),
            ],
          ),
          const SizedBox(height: 18),
          ReminderBlock(
            isOn: draft.remindersEnabled,
            hour: draft.reminderHour,
            minute: draft.reminderMinute,
            onSwitched: (isOn) =>
                onChanged(draft.copyWith(remindersEnabled: isOn)),
            onTimeChanged: (hour, minute) => onChanged(
              draft.copyWith(
                remindersEnabled: true,
                reminderHour: hour,
                reminderMinute: minute,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
