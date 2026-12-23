//
//  pushlog
//  day_sheet.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/app/app_routes.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/button_size.dart';
import 'package:pushlog/core/views/widgets/button_tone.dart';
import 'package:pushlog/core/views/widgets/confirm_sheet.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/core/views/widgets/stat_row.dart';
import 'package:pushlog/history/models/day_pick.dart';
import 'package:pushlog/history/models/depth_change.dart';
import 'package:pushlog/history/views/widgets/day_sets.dart';
import 'package:pushlog/history/views/widgets/day_total.dart';
import 'package:pushlog/history/views/widgets/fix_set_sheet.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/platform/health/health_app.dart';
import 'package:pushlog/workout/models/data/day_log.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// One day: every set, every rep, and the way to put a set right.
class DaySheet extends StatefulWidget {
  const DaySheet({required this.day, super.key});

  final DateTime day;

  @override
  State<DaySheet> createState() => _DaySheetState();
}

class _DaySheetState extends State<DaySheet> {
  /// Null until something is touched. The buttons then act on the last set,
  /// which is the one most likely to have just gone wrong.
  final ValueNotifier<DayPick?> pick = ValueNotifier(null);

  @override
  void dispose() {
    pick.dispose();
    super.dispose();
  }

  WorkoutSession? chosenIn(DayLog log, DayPick? picked) {
    for (final session in log.sessions) {
      if (session.id == picked?.sessionId) return session;
    }
    return log.sessions.lastOrNull;
  }

  Future<void> fix(WorkoutSession session, int number) => AppRoutes.sheet<void>(
    context,
    (_) => FixSetSheet(session: session, number: number),
  );

  Future<void> delete(WorkoutSession session, int number) async {
    final l10n = context.l10n;
    final workout = context.read<WorkoutBloc>();
    final isSure = await ConfirmSheet.ask(
      context,
      title: l10n.deleteSetTitle(number),
      message: l10n.deleteSetHelp(session.reps),
      confirmLabel: l10n.deleteSet(number),
    );
    if (!isSure) return;
    workout.add(DeleteSessionEvent(session.id));
    if (mounted) pick.value = null;
  }

  List<({String value, String label})> statsFor(DayLog log) {
    final l10n = context.l10n;
    final each = log.timePerRep;
    return [
      if (each != null)
        (value: l10n.secondsLong(formatSeconds(each)), label: l10n.statEachRep),
      if (log.heartRate != null)
        (value: '${log.heartRate}', label: l10n.statHeartRate),
      if (log.calories != null)
        (value: '${log.calories}', label: l10n.statKcal),
      if (each != null)
        (value: '${log.repsByHand}', label: l10n.statAddedByHand),
    ];
  }

  String? noteFor(DayLog log) {
    final l10n = context.l10n;
    final change = DepthChange.of(log);
    if (change == null) return null;
    if (change.isSteady) return l10n.daySteady;
    if (!change.isShallower) return null;
    return log.sessions.length == 1
        ? l10n.dayShallowerOne(change.from, change.to)
        : l10n.dayShallower(change.set, change.from, change.to);
  }

  String? hintFor(DayLog log) {
    final l10n = context.l10n;
    final isMeasured = log.averageDepth != null;
    if (log.sessions.length > 1) {
      return isMeasured ? l10n.dayHintBoth : l10n.dayHintSets;
    }
    return isMeasured ? l10n.dayHintReps : null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WorkoutBloc, WorkoutState>(
      // The last set of the day is gone, and the day with it.
      listenWhen: (_, state) =>
          state is WorkoutLoaded && state.countOn(widget.day) == 0,
      listener: (context, _) => AppRoutes.close<void>(context),
      builder: (context, state) {
        if (state is! WorkoutLoaded) return const SizedBox.shrink();
        final log = state.logOn(widget.day);
        return ValueListenableBuilder<DayPick?>(
          valueListenable: pick,
          builder: (context, picked, _) => buildDay(
            context,
            log: log,
            reps: state.countOn(widget.day),
            picked: picked,
          ),
        );
      },
    );
  }

  Widget buildDay(
    BuildContext context, {
    required DayLog log,
    required int reps,
    required DayPick? picked,
  }) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final chosen = chosenIn(log, picked);
    final number = chosen == null ? 0 : log.sessions.indexOf(chosen) + 1;
    final stats = statsFor(log);
    final note = noteFor(log);
    final hint = picked == null ? hintFor(log) : null;
    final isOnlyTotal = log.reps < reps;
    final rule = ColoredBox(
      color: theme.line,
      child: const SizedBox(height: 1, width: double.infinity),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppLayout.side,
              6,
              AppLayout.side,
              12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DayTotal(day: widget.day, log: log, reps: reps),
                if (log.sessions.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  DaySets(
                    log: log,
                    picked: picked,
                    chosen: chosen?.id,
                    onPick: (next) => pick.value = next,
                  ),
                ],
                AnimatedSize(
                  duration: AppMotion.duration(context, AppMotion.base),
                  curve: AppMotion.settle,
                  alignment: Alignment.topLeft,
                  child: hint == null
                      ? const SizedBox(width: double.infinity)
                      : Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(hint, style: AppType.note(theme.ink2)),
                        ),
                ),
                if (isOnlyTotal) ...[
                  const SizedBox(height: 14),
                  Text(l10n.dayOld, style: AppType.body(theme.ink)),
                ],
                if (note != null) ...[
                  const SizedBox(height: 14),
                  Text(note, style: AppType.body(theme.ink)),
                ],
                if (stats.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  rule,
                  const SizedBox(height: 22),
                  StatRow(stats: stats),
                  const SizedBox(height: 14),
                  rule,
                ],
                if (log.sessions.any((session) => session.isInHealth)) ...[
                  const SizedBox(height: 16),
                  MergeSemantics(
                    child: Row(
                      children: [
                        Icon(AppIcons.done, size: 21, color: theme.ink),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            l10n.dayInHealth(healthAppName(l10n)),
                            style: AppType.meta(theme.ink2),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (chosen != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppLayout.side,
              4,
              AppLayout.side,
              8,
            ),
            child: Row(
              children: [
                Expanded(
                  child: PushlogButton(
                    label: l10n.fixSet(number),
                    tone: ButtonTone.quiet,
                    size: ButtonSize.medium,
                    onPressed: () => unawaited(fix(chosen, number)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PushlogButton(
                    label: l10n.deleteSet(number),
                    tone: ButtonTone.remove,
                    size: ButtonSize.medium,
                    onPressed: () => unawaited(delete(chosen, number)),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
