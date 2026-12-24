//
//  pushlog
//  training_group.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:pushlog/app/app_routes.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/ledger_row.dart';
import 'package:pushlog/core/views/widgets/press_feedback.dart';
import 'package:pushlog/core/views/widgets/section_heading.dart';
import 'package:pushlog/core/views/widgets/settling_switch.dart';
import 'package:pushlog/core/views/widgets/time_sheet.dart';
import 'package:pushlog/injection.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/settings/services/alert_access.dart';
import 'package:pushlog/settings/views/widgets/switch_row.dart';
import 'package:pushlog/training/views/pages/plan_page.dart';
import 'package:pushlog/training/views/widgets/plan_words.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';

/// The plan, and when to be nudged about it.
class TrainingGroup extends StatelessWidget {
  const TrainingGroup({
    required this.day,
    required this.preferences,
    super.key,
  });

  final DateTime day;
  final WorkoutPreferences preferences;

  /// The server warns about a run at nine in the evening, wherever someone
  /// is.
  static const int runWarningHour = 21;

  Future<void> pickTime(BuildContext context) async {
    final chosen = await TimeSheet.ask(
      context,
      hour: preferences.reminderHour,
      minute: preferences.reminderMinute,
    );
    if (chosen == null || !context.mounted) return;
    await getIt<AlertAccess>().change(
      context,
      isOn: true,
      apply: (now) => now.copyWith(
        remindersEnabled: true,
        reminderHour: chosen.hour,
        reminderMinute: chosen.minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final plan = preferences.trainingPlan;
    String clock(int hour, int minute) =>
        formatClock(context, DateTime(2026, 1, 1, hour, minute));
    final time = clock(preferences.reminderHour, preferences.reminderMinute);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(l10n.groupTraining),
        if (plan != null)
          LedgerRow(
            label: l10n.yourPlan,
            detail: PlanWords.days(plan.profile.preferredWeekdays, l10n),
            value: plan.isFinished(day)
                ? l10n.planOver
                : l10n.weekOf(
                    plan.weekIndexFor(day) + 1,
                    plan.profile.durationWeeks,
                  ),
            minHeight: 59,
            onTap: () => unawaited(
              AppRoutes.push<void>(context, (_) => const PlanPage()),
            ),
          ),
        LedgerRow(
          label: l10n.remindMe,
          detail: l10n.remindTrainingDays,
          minHeight: 59,
          readsAsOne: false,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PressFeedback(
                onTap: () => unawaited(pickTime(context)),
                semanticLabel: '${l10n.remindMeAt} $time. ${l10n.changeTime}',
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppLayout.minTapTarget,
                    minWidth: AppLayout.minTapTarget,
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      time,
                      style:
                          AppType.value(
                            preferences.remindersEnabled
                                ? theme.ink
                                : theme.ink3,
                          ).copyWith(
                            decoration: TextDecoration.underline,
                            decorationColor: theme.slotMark,
                          ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SettlingSwitch(
                isOn: preferences.remindersEnabled,
                label: '${l10n.remindMe}, ${l10n.remindTrainingDays}',
                onChanged: ({required isOn}) => getIt<AlertAccess>().change(
                  context,
                  isOn: isOn,
                  apply: (now) => now.copyWith(remindersEnabled: isOn),
                ),
              ),
            ],
          ),
        ),
        SwitchRow(
          label: l10n.alertRun,
          detail: l10n.alertRunHelp(clock(runWarningHour, 0)),
          isOn: preferences.streakRemindersEnabled,
          onChanged: ({required isOn}) => getIt<AlertAccess>().change(
            context,
            isOn: isOn,
            apply: (now) => now.copyWith(streakRemindersEnabled: isOn),
          ),
        ),
        SwitchRow(
          label: l10n.alertAway,
          detail: l10n.alertAwayHelp,
          hasRule: false,
          isOn: preferences.comebackRemindersEnabled,
          onChanged: ({required isOn}) => getIt<AlertAccess>().change(
            context,
            isOn: isOn,
            apply: (now) => now.copyWith(comebackRemindersEnabled: isOn),
          ),
        ),
      ],
    );
  }
}
