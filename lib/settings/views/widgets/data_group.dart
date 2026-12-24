//
//  pushlog
//  data_group.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/utils/share_text.dart';
import 'package:pushlog/core/utils/since.dart';
import 'package:pushlog/core/views/widgets/confirm_sheet.dart';
import 'package:pushlog/core/views/widgets/ledger_row.dart';
import 'package:pushlog/core/views/widgets/notice.dart';
import 'package:pushlog/core/views/widgets/section_heading.dart';
import 'package:pushlog/injection.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/settings/services/data_export.dart';
import 'package:pushlog/weight/models/repos/abs/weight_repository.dart';
import 'package:pushlog/weight/state/weight_cubit.dart';
import 'package:pushlog/workout/models/repos/abs/workout_repository.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// Where someone's training is kept, and the two ways to take it out.
class DataGroup extends StatelessWidget {
  const DataGroup({required this.state, super.key});

  final WorkoutLoaded state;

  Future<void> export(BuildContext context) async {
    final l10n = context.l10n;
    final origin = shareOriginOf(context);
    var isShared = false;
    try {
      isShared = await DataExport(
        workouts: getIt<WorkoutRepository>(),
        weights: getIt<WeightRepository>(),
      ).share(origin: origin);
    } on Exception {
      isShared = false;
    }
    if (isShared || !context.mounted) return;
    Notice.problem(
      context,
      l10n.exportFailed,
      detail: l10n.exportFailedHelp,
    );
  }

  Future<void> clear(BuildContext context) async {
    final l10n = context.l10n;
    final workouts = context.read<WorkoutBloc>();
    final weights = context.read<WeightCubit>();
    final isSure = await ConfirmSheet.ask(
      context,
      title: l10n.clearTitle,
      message: l10n.clearHelp,
      confirmLabel: l10n.clearAction,
    );
    if (!isSure) return;
    workouts.add(const ResetWorkoutDataEvent());
    await weights.reset();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final savedAt = state.lastSyncedAt;
    final failure = state.syncError;
    final hasFailed = failure != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(l10n.groupData),
        LedgerRow(
          label: hasFailed
              ? l10n.backupFailed
              : savedAt == null
              ? l10n.backedUpNever
              : l10n.backedUp,
          detail: hasFailed
              ? switch (failure.code) {
                  // Trying again will not help, so do not suggest it.
                  'snapshot_too_large' ||
                  'request_too_large' => l10n.backupTooLongHelp,
                  _ => l10n.backupFailedHelp,
                }
              : savedAt == null
              ? null
              : formatSince(context, savedAt),
          value: state.isSyncing ? l10n.backingUp : l10n.backUpNow,
          minHeight: 59,
          trailing: Icon(
            AppIcons.again,
            size: 16,
            color: state.isSyncing ? theme.slotMark : theme.ink3,
          ),
          onTap: state.isSyncing
              ? null
              : () => context.read<WorkoutBloc>().add(
                  const SyncWorkoutDataEvent(),
                ),
        ),
        Builder(
          // The share sheet points at the row it came from.
          builder: (row) => LedgerRow(
            label: l10n.exportCopy,
            detail: l10n.exportHelp,
            minHeight: 59,
            onTap: () => unawaited(export(row)),
          ),
        ),
        LedgerRow(
          label: l10n.clearAll,
          hasRule: false,
          onTap: () => unawaited(clear(context)),
        ),
      ],
    );
  }
}
