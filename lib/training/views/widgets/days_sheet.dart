//
//  pushlog
//  days_sheet.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/core/views/widgets/pushlog_sheet.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/training/models/plan_draft.dart';
import 'package:pushlog/training/views/widgets/day_columns.dart';

/// Changes the days of a plan that is already running.
class DaysSheet extends StatefulWidget {
  const DaysSheet({
    required this.weekdays,
    required this.sets,
    required this.repsPerSet,
    super.key,
  });

  final List<int> weekdays;
  final int sets;
  final int repsPerSet;

  /// The new days, or null when the sheet was put away.
  static Future<List<int>?> ask(
    BuildContext context, {
    required List<int> weekdays,
    required int sets,
    required int repsPerSet,
  }) => PushlogSheet.show<List<int>>(
    context,
    builder: (_) =>
        DaysSheet(weekdays: weekdays, sets: sets, repsPerSet: repsPerSet),
  );

  @override
  State<DaysSheet> createState() => _DaysSheetState();
}

class _DaysSheetState extends State<DaysSheet> {
  late final ValueNotifier<List<int>> days = ValueNotifier(widget.weekdays);

  void toggle(int weekday) => days.value = days.value.contains(weekday)
      ? [
          for (final day in days.value)
            if (day != weekday) day,
        ]
      : ([...days.value, weekday]..sort());

  @override
  void dispose() {
    days.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final height = (MediaQuery.sizeOf(context).height - 420).clamp(210, 344);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppLayout.side,
        6,
        AppLayout.side,
        12,
      ),
      child: ValueListenableBuilder<List<int>>(
        valueListenable: days,
        builder: (context, chosen, _) {
          final hasEnough = chosen.length >= PlanDraft.fewestDays;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.daysTitle,
                  style: AppType.number(38, color: theme.ink),
                ),
              ),
              const SizedBox(height: 2),
              Text(l10n.daysSheetHelp, style: AppType.body(theme.ink2)),
              const SizedBox(height: 16),
              DayColumns(
                weekdays: chosen,
                sets: widget.sets,
                repsPerSet: widget.repsPerSet,
                height: height.toDouble(),
                onToggle: toggle,
              ),
              const SizedBox(height: 14),
              Text(
                hasEnough ? l10n.daysAWeek(chosen.length) : l10n.daysTooFew,
                style: AppType.row(theme.ink, weight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              PushlogButton(
                label: l10n.daysSave,
                onPressed: hasEnough
                    ? () => Navigator.of(context).pop(chosen)
                    : null,
              ),
            ],
          );
        },
      ),
    );
  }
}
