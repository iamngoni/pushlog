//
//  pushlog
//  reminder_block.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/clock_figure.dart';
import 'package:pushlog/core/views/widgets/press_feedback.dart';
import 'package:pushlog/core/views/widgets/pushlog_switch.dart';
import 'package:pushlog/core/views/widgets/time_sheet.dart';
import 'package:pushlog/l10n/l10n.dart';

/// When to be reminded on a training day, if at all.
class ReminderBlock extends StatelessWidget {
  const ReminderBlock({
    required this.isOn,
    required this.hour,
    required this.minute,
    required this.onSwitched,
    required this.onTimeChanged,
    super.key,
  });

  final bool isOn;
  final int hour;
  final int minute;
  final ValueChanged<bool> onSwitched;

  /// Picking a time also switches the reminder on. Nobody chooses one for a
  /// reminder they do not want.
  final void Function(int hour, int minute) onTimeChanged;

  Future<void> pick(BuildContext context) async {
    final chosen = await TimeSheet.ask(context, hour: hour, minute: minute);
    if (chosen == null) return;
    onTimeChanged(chosen.hour, chosen.minute);
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final time = formatClock(context, DateTime(2026, 1, 1, hour, minute));
    final ink = isOn ? theme.ink : theme.ink3;
    return Container(
      constraints: const BoxConstraints(minHeight: 116),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      decoration: BoxDecoration(
        color: theme.slot,
        borderRadius: BorderRadius.circular(AppRadius.block),
      ),
      child: Row(
        children: [
          Expanded(
            child: PressFeedback(
              onTap: () => unawaited(pick(context)),
              semanticLabel: '${l10n.remindMeAt} $time. ${l10n.changeTime}',
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.remindMeAt, style: AppType.meta(theme.ink2)),
                  Row(
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: ClockFigure(time, size: 62, color: ink),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Icon(AppIcons.down, size: 16, color: theme.ink2),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              PushlogSwitch(
                isOn: isOn,
                onChanged: onSwitched,
                label: '${l10n.remindMeAt} $time',
              ),
              const SizedBox(height: 14),
              Text(l10n.remindTrainingDays, style: AppType.meta(theme.ink2)),
            ],
          ),
        ],
      ),
    );
  }
}
