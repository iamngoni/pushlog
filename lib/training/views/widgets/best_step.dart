//
//  pushlog
//  best_step.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/action_row.dart';
import 'package:pushlog/core/views/widgets/page_body.dart';
import 'package:pushlog/core/views/widgets/rep_slider.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/training/models/plan_draft.dart';
import 'package:pushlog/training/views/widgets/best_figure.dart';

/// Step one: how many someone can do now.
class BestStep extends StatelessWidget {
  const BestStep({
    required this.draft,
    required this.onChanged,
    required this.onTest,
    super.key,
  });

  final PlanDraft draft;
  final ValueChanged<PlanDraft> onChanged;

  /// Opens the camera and counts one set to the end.
  final VoidCallback onTest;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final week = draft.toPlan(DateTime.now()).weekAt(0);
    final isOnKnees = draft.isOnKnees;
    return LayoutBuilder(
      builder: (context, constraints) => PageBody(
        top: 16,
        children: [
          Semantics(
            header: true,
            child: Text(
              isOnKnees ? l10n.bestKneesTitle : l10n.bestTitle,
              style: AppType.number(42, color: theme.ink, height: 1.02),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isOnKnees ? l10n.bestKneesHint : l10n.bestHelp,
            style: AppType.body(theme.ink2),
          ),
          const SizedBox(height: 35),
          BestFigure(
            reps: draft.best,
            label: l10n.bestStartsWith,
            value: l10n.setsOf(week.sets, week.repsPerSet),
            size: (constraints.maxHeight * 0.36).clamp(120, 226),
          ),
          const SizedBox(height: 12),
          RepSlider(
            reps: draft.best,
            label: l10n.bestSlider,
            isDone: draft.isMeasured,
            onChanged: (reps) => onChanged(draft.withBest(reps)),
          ),
          const SizedBox(height: 10),
          ActionRow(
            icon: AppIcons.phoneCamera,
            title: l10n.bestTest,
            detail: l10n.bestTestHelp,
            hasRule: true,
            onTap: onTest,
          ),
          ActionRow(
            icon: isOnKnees ? AppIcons.up : AppIcons.wall,
            title: isOnKnees ? l10n.bestFull : l10n.bestKnees,
            detail: isOnKnees ? l10n.bestFullHelp : l10n.bestKneesHelp,
            onTap: () => onChanged(draft.switched()),
          ),
        ],
      ),
    );
  }
}
