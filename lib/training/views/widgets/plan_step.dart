//
//  pushlog
//  plan_step.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/choice_sheet.dart';
import 'package:pushlog/core/views/widgets/ledger_row.dart';
import 'package:pushlog/core/views/widgets/page_body.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/training/models/plan_draft.dart';
import 'package:pushlog/training/models/plan_week.dart';
import 'package:pushlog/training/models/training_plan.dart';
import 'package:pushlog/training/views/widgets/plan_weeks.dart';
import 'package:pushlog/training/views/widgets/plan_words.dart';
import 'package:pushlog/training/views/widgets/target_sheet.dart';

/// Step three: every week of the plan, and the three things that shape it.
class PlanStep extends StatelessWidget {
  const PlanStep({
    required this.draft,
    required this.plan,
    required this.onChanged,
    super.key,
  });

  final PlanDraft draft;
  final TrainingPlan plan;
  final ValueChanged<PlanDraft> onChanged;

  Future<void> pickGoal(BuildContext context) async {
    final l10n = context.l10n;
    final goal = await ChoiceSheet.ask<TrainingGoal>(
      context,
      title: l10n.planGoal,
      options: PlanWords.goalOptions(l10n),
      chosen: draft.goal,
    );
    if (goal == null) return;
    final next = draft.copyWith(goal: goal);
    onChanged(next);
    if (goal != TrainingGoal.custom || !context.mounted) return;
    await pickTarget(context, next);
  }

  Future<void> pickTarget(BuildContext context, PlanDraft from) async {
    final target = await TargetSheet.ask(
      context,
      best: from.best,
      target: from.target,
    );
    if (target == null) return;
    onChanged(
      from.copyWith(
        chosenTarget: target,
        // Aiming higher is the one thing "keep what I have" is not.
        goal: from.goal == TrainingGoal.maintainAbility
            ? TrainingGoal.custom
            : from.goal,
      ),
    );
  }

  Future<void> pickLength(BuildContext context) async {
    final l10n = context.l10n;
    final weeks = await ChoiceSheet.ask<int>(
      context,
      title: l10n.lengthTitle,
      help: l10n.lengthHelp,
      options: PlanWords.lengthOptions(
        PlanDraft.lengths,
        l10n,
        endOf: (weeks) =>
            addDays(plan.startDate, weeks * DateTime.daysPerWeek - 1),
      ),
      chosen: draft.weeks,
    );
    if (weeks != null) onChanged(draft.copyWith(weeks: weeks));
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final profile = plan.profile;
    final best = profile.baselineMaxReps;
    final target = profile.targetMaxReps;
    final weeks = profile.durationWeeks;
    return PageBody(
      top: 14,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Semantics(
            header: true,
            child: Text(
              target > best
                  ? l10n.planFromTo(best, target, weeks)
                  : l10n.planHold(best, weeks),
              style: AppType.number(39.5, color: theme.ink, height: 1.02),
            ),
          ),
        ),
        const SizedBox(height: 7),
        Text(PlanWords.climb(plan, l10n), style: AppType.body(theme.ink2)),
        const SizedBox(height: 14),
        PlanWeeks(
          weeks: PlanWeek.preview(plan),
          rowHeight: 26,
          marksStart: true,
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(AppIcons.flag, size: 15, color: theme.ink),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                l10n.planTestNote,
                style: AppType.meta(theme.ink2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(height: 1, color: theme.line),
        LedgerRow(
          label: l10n.planGoal,
          value: PlanWords.goal(profile.goal, l10n),
          quietLabel: true,
          minHeight: 47,
          onTap: () => unawaited(pickGoal(context)),
        ),
        LedgerRow(
          label: l10n.planTarget,
          value: l10n.planTargetBy(target, formatShortDay(plan.endDate)),
          quietLabel: true,
          minHeight: 47,
          onTap: () => unawaited(pickTarget(context, draft)),
        ),
        LedgerRow(
          label: l10n.planLength,
          value: l10n.planWeeks(weeks),
          quietLabel: true,
          minHeight: 47,
          hasRule: false,
          onTap: () => unawaited(pickLength(context)),
        ),
      ],
    );
  }
}
