//
//  pushlog
//  today_training.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/views/widgets/button_tone.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/today/models/day_outlook.dart';
import 'package:pushlog/today/views/widgets/next_step.dart';
import 'package:pushlog/today/views/widgets/sets_block.dart';
import 'package:pushlog/today/views/widgets/today_count.dart';

/// Today while there are still sets to do.
class TodayTraining extends StatelessWidget {
  const TodayTraining({
    required this.outlook,
    required this.adding,
    required this.onAddingChanged,
    required this.onLog,
    required this.onCount,
    this.rowHeight = 88,
    super.key,
  });

  final DayOutlook outlook;

  /// Reps chosen with the handle and not saved yet.
  final int adding;
  final ValueChanged<int> onAddingChanged;
  final ValueChanged<int> onLog;

  /// Opens the camera for the set in hand.
  final VoidCallback onCount;

  final double rowHeight;

  String leadIn(AppLocalizations l10n) {
    if (adding > 0) return l10n.addingByHand(adding);
    final current = outlook.current;
    if (current == null) return l10n.doneForToday;
    if (outlook.reps == 0) return l10n.startWithSet(current.number);
    return l10n.toGoInSet(current.left, current.number);
  }

  String factIn(AppLocalizations l10n) {
    if (adding > 0) return l10n.leftAfterThis(outlook.left - adding);
    final session = outlook.session!;
    return outlook.plan!.profile.isOnKnees
        ? l10n.setsOfOnKnees(session.sets, session.repsPerSet)
        : l10n.setsOf(session.sets, session.repsPerSet);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TodayCount(
          reps: outlook.reps + adding,
          target: outlook.target,
          isInstant: adding > 0,
        ),
        NextStep(lead: leadIn(l10n), fact: factIn(l10n)),
        SetsBlock(
          lanes: outlook.lanes,
          adding: adding,
          onAddingChanged: onAddingChanged,
          rowHeight: rowHeight,
        ),
        const SizedBox(height: 14),
        if (adding == 0)
          PushlogButton(
            label: l10n.countSet(outlook.current?.number ?? 1),
            icon: AppIcons.phoneCamera,
            onPressed: onCount,
          )
        else
          Row(
            children: [
              Expanded(
                child: PushlogButton(
                  label: l10n.logReps(adding),
                  onPressed: () => onLog(adding),
                ),
              ),
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 116),
                child: PushlogButton(
                  label: l10n.cancel,
                  tone: ButtonTone.quiet,
                  expand: false,
                  onPressed: () => onAddingChanged(0),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
