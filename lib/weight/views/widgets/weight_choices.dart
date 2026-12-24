//
//  pushlog
//  weight_choices.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/core/views/widgets/choice_sheet.dart';
import 'package:pushlog/core/views/widgets/ledger_row.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/weight/models/data/weight_settings.dart';
import 'package:pushlog/weight/models/weight_sharing.dart';
import 'package:pushlog/weight/state/weight_cubit.dart';

/// Goal, who sees what, and the unit.
class WeightChoices extends StatelessWidget {
  const WeightChoices({required this.settings, super.key});

  final WeightSettings settings;

  static String goalOf(WeightGoal goal, AppLocalizations l10n) =>
      switch (goal) {
        WeightGoal.lose => l10n.weightGoalLose,
        WeightGoal.maintain => l10n.weightGoalHold,
        WeightGoal.gain => l10n.weightGoalGain,
      };

  static String sharingOf(WeightSharing sharing, AppLocalizations l10n) =>
      switch (sharing) {
        WeightSharing.nothing => l10n.weightSeeNothing,
        WeightSharing.change => l10n.weightSeeChange,
        WeightSharing.changeAndWeight => l10n.weightSeeAll,
      };

  static String sharingDetail(WeightSharing sharing, AppLocalizations l10n) =>
      switch (sharing) {
        WeightSharing.nothing => l10n.weightSeeNothingHelp,
        WeightSharing.change => l10n.weightSeeChangeHelp,
        WeightSharing.changeAndWeight => l10n.weightSeeAllHelp,
      };

  static String unitOf(WeightUnit unit, AppLocalizations l10n) =>
      switch (unit) {
        WeightUnit.kg => l10n.unitKg,
        WeightUnit.lb => l10n.unitLb,
      };

  Future<void> chooseGoal(BuildContext context) async {
    final l10n = context.l10n;
    final weight = context.read<WeightCubit>();
    final goal = await ChoiceSheet.ask<WeightGoal>(
      context,
      title: l10n.weightGoal,
      help: l10n.weightGoalHelp,
      chosen: settings.goal,
      options: [
        for (final goal in WeightGoal.values)
          (value: goal, label: goalOf(goal, l10n), detail: null),
      ],
    );
    if (goal == null) return;
    await weight.updateSettings(weight.state.settings.copyWith(goal: goal));
  }

  static Future<void> chooseSharing(
    BuildContext context,
    WeightSettings settings,
  ) async {
    final l10n = context.l10n;
    final weight = context.read<WeightCubit>();
    final sharing = await ChoiceSheet.ask<WeightSharing>(
      context,
      title: l10n.weightFriendsSee,
      chosen: WeightSharing.of(settings),
      options: [
        for (final sharing in WeightSharing.values)
          (
            value: sharing,
            label: sharingOf(sharing, l10n),
            detail: sharingDetail(sharing, l10n),
          ),
      ],
    );
    if (sharing == null) return;
    await weight.updateSettings(sharing.applyTo(weight.state.settings));
  }

  Future<void> chooseUnit(BuildContext context) async {
    final l10n = context.l10n;
    final weight = context.read<WeightCubit>();
    final unit = await ChoiceSheet.ask<WeightUnit>(
      context,
      title: l10n.weightUnit,
      chosen: settings.unit,
      options: [
        for (final unit in WeightUnit.values)
          (value: unit, label: unitOf(unit, l10n), detail: null),
      ],
    );
    if (unit == null) return;
    await weight.updateSettings(weight.state.settings.copyWith(unit: unit));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        LedgerRow(
          label: l10n.weightGoal,
          value: goalOf(settings.goal, l10n),
          quietValue: true,
          minHeight: 50,
          onTap: () => unawaited(chooseGoal(context)),
        ),
        LedgerRow(
          label: l10n.weightFriendsSee,
          value: sharingOf(WeightSharing.of(settings), l10n),
          quietValue: true,
          minHeight: 50,
          onTap: () => unawaited(chooseSharing(context, settings)),
        ),
        LedgerRow(
          label: l10n.weightUnit,
          value: unitOf(settings.unit, l10n),
          quietValue: true,
          minHeight: 50,
          hasRule: false,
          onTap: () => unawaited(chooseUnit(context)),
        ),
      ],
    );
  }
}
