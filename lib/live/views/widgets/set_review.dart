//
//  pushlog
//  set_review.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';
import 'package:pushlog/core/views/widgets/bottom_actions.dart';
import 'package:pushlog/core/views/widgets/button_tone.dart';
import 'package:pushlog/core/views/widgets/ledger_row.dart';
import 'package:pushlog/core/views/widgets/page_body.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/core/views/widgets/pushlog_page.dart';
import 'package:pushlog/core/views/widgets/square_button.dart';
import 'package:pushlog/core/views/widgets/stat_row.dart';
import 'package:pushlog/friends/models/race.dart';
import 'package:pushlog/friends/models/race_standing.dart';
import 'package:pushlog/friends/state/friends_cubit.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/live/models/count_request.dart';
import 'package:pushlog/live/state/counting/counting_bloc.dart';
import 'package:pushlog/live/views/widgets/depth_block.dart';
import 'package:pushlog/live/views/widgets/effort_picker.dart';
import 'package:pushlog/platform/health/health_app.dart';
import 'package:pushlog/training/models/best_test.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// The set you have just done, before it is saved.
class SetReview extends StatelessWidget {
  const SetReview({
    required this.request,
    required this.onDiscard,
    required this.onSave,
    super.key,
  });

  final CountRequest request;
  final VoidCallback onDiscard;
  final VoidCallback onSave;

  String titleFor(CountingState state, AppLocalizations l10n) =>
      switch (request) {
        CountSet(:final number) =>
          state.isByCamera
              ? l10n.reviewByCamera(number)
              : l10n.reviewByHand(number),
        CountTest() => l10n.reviewTest,
        CountExtra() || CountBaseline() =>
          state.isByCamera ? l10n.reviewExtraByCamera : l10n.reviewExtraByHand,
      };

  List<({String value, String label})> statsFor(
    CountingState state,
    AppLocalizations l10n,
  ) {
    final each = state.timePerRep;
    return [
      (value: formatStopwatch(state.elapsed), label: l10n.statTotalTime),
      if (each != null)
        (value: l10n.secondsLong(formatSeconds(each)), label: l10n.statEachRep),
      if (state.heartRate != null)
        (value: '${state.heartRate}', label: l10n.statHeartRate),
      if (state.calories != null)
        (value: '${state.calories!.round()}', label: l10n.statKcal),
      if (state.isByCamera &&
          state.repsByHand > 0 &&
          (state.heartRate == null || state.calories == null))
        (value: '${state.repsByHand}', label: l10n.statByHand),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    return BlocBuilder<CountingBloc, CountingState>(
      builder: (context, state) {
        final bloc = context.read<CountingBloc>();
        return PushlogPage(
          bottom: BottomActions(
            child: Row(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 116),
                  child: PushlogButton(
                    label: l10n.discard,
                    tone: ButtonTone.quiet,
                    expand: false,
                    onPressed: state.isSaving ? null : onDiscard,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PushlogButton(
                    label: l10n.saveReps(state.reps),
                    isBusy: state.isSaving,
                    onPressed: onSave,
                  ),
                ),
              ],
            ),
          ),
          child: PageBody(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppLayout.minTapTarget,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          titleFor(state, l10n),
                          style: AppType.section(theme.ink),
                        ),
                      ),
                    ),
                    if (state.endedAt != null)
                      Text(
                        formatClock(context, state.endedAt!),
                        style: AppType.meta(theme.ink2),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: BigNumber(
                        '${state.reps}',
                        size: 179,
                        spacing: -4.4,
                        color: theme.ink,
                        semanticsLabel: l10n.addByHandValue(state.reps),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(l10n.fixCount, style: AppType.meta(theme.ink2)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          SquareButton(
                            icon: AppIcons.minus,
                            label: l10n.oneFewer,
                            width: 62,
                            height: 52,
                            radius: AppRadius.mediumButton,
                            onPressed: state.reps > 1 && !state.isSaving
                                ? () => bloc.add(
                                    CountingCountFixed(state.reps - 1),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 8),
                          SquareButton(
                            icon: AppIcons.plus,
                            label: l10n.oneMore,
                            width: 62,
                            height: 52,
                            radius: AppRadius.mediumButton,
                            onPressed: state.isSaving
                                ? null
                                : () => bloc.add(
                                    CountingCountFixed(state.reps + 1),
                                  ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DepthBlock(
                marks: state.marks,
                left: state.deepest == null
                    ? l10n.depthUnknown
                    : l10n.depthDeepest(state.deepest!),
                right: state.lastDepth == null
                    ? null
                    : l10n.depthLast(state.lastDepth!),
              ),
              const SizedBox(height: 22),
              StatRow(stats: statsFor(state, l10n)),
              const SizedBox(height: 14),
              ColoredBox(
                color: theme.line,
                child: const SizedBox(height: 1),
              ),
              const SizedBox(height: 17),
              EffortPicker(
                effort: state.effort,
                onChanged: (next) => bloc.add(CountingEffortChosen(next)),
              ),
              const SizedBox(height: 10),
              ColoredBox(
                color: theme.line,
                child: const SizedBox(height: 1),
              ),
              ...rowsFor(context, state),
            ],
          ),
        );
      },
    );
  }

  /// What saving this will change.
  List<Widget> rowsFor(BuildContext context, CountingState state) {
    final l10n = context.l10n;
    final workout = context.watch<WorkoutBloc>().state;
    final auth = context.watch<AuthCubit>().state;
    final friends = context.watch<FriendsCubit>().state;
    if (workout is! WorkoutLoaded) return const [];

    final today = DateTime.now();
    // Once it is being saved the set is already in today's count.
    final isIn = workout.sessions.any((set) => set.id == state.sessionId);
    final after = workout.countOn(today) + (isIn ? 0 : state.reps);
    final plan = workout.preferences.trainingPlan;
    final target = plan?.sessionFor(today).totalReps ?? 0;
    final race = auth is AuthAuthenticated && friends.leaderboard.isNotEmpty
        ? Race.of(
            me: auth.profile,
            board: friends.leaderboard,
            todayCount: after,
            weekCount: workout.weekCount,
            totalAllTime: workout.totalAllTime,
          )
        : null;
    final rival = race?.rival;
    final next = request is CountTest && plan != null
        ? plan
              .withTest(BestTest(date: today, reps: state.reps))
              .sessionAfter(plan.startOfWeek(plan.weekIndexFor(today) + 1))
        : null;

    final rows = [
      (
        label: l10n.reviewToday,
        value: target == 0
            ? l10n.reviewTodayPlain(after)
            : after >= target
            ? l10n.reviewTodayDone(after, target)
            : l10n.reviewTodayOf(after, target),
        isQuiet: false,
      ),
      if (next != null)
        (
          label: l10n.reviewPlanNext,
          value: l10n.setsOf(next.sets, next.repsPerSet),
          isQuiet: false,
        ),
      if (race != null && rival != null)
        (
          label: race.standing == RaceStanding.ahead
              ? l10n.reviewLead(rival.label)
              : l10n.reviewGap(rival.label),
          value: l10n.reviewGapValue(race.gap),
          isQuiet: true,
        ),
      if (workout.preferences.healthSyncEnabled)
        (
          label: healthAppName(l10n),
          value: l10n.healthSavesAs,
          isQuiet: true,
        ),
    ];
    return [
      for (final (index, row) in rows.indexed)
        LedgerRow(
          label: row.label,
          value: row.value,
          quietValue: row.isQuiet,
          hasRule: index < rows.length - 1,
          minHeight: 46,
        ),
    ];
  }
}
