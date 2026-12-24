//
//  pushlog
//  plan_page.dart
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
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/action_row.dart';
import 'package:pushlog/core/views/widgets/choice_sheet.dart';
import 'package:pushlog/core/views/widgets/ledger_row.dart';
import 'package:pushlog/core/views/widgets/page_body.dart';
import 'package:pushlog/core/views/widgets/page_header.dart';
import 'package:pushlog/core/views/widgets/pushlog_page.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/live/models/count_request.dart';
import 'package:pushlog/live/views/pages/counting_page.dart';
import 'package:pushlog/training/models/plan_changes.dart';
import 'package:pushlog/training/models/plan_week.dart';
import 'package:pushlog/training/models/training_plan.dart';
import 'package:pushlog/training/views/pages/plan_setup_page.dart';
import 'package:pushlog/training/views/widgets/days_sheet.dart';
import 'package:pushlog/training/views/widgets/plan_key.dart';
import 'package:pushlog/training/views/widgets/plan_weeks.dart';
import 'package:pushlog/training/views/widgets/plan_words.dart';
import 'package:pushlog/training/views/widgets/target_sheet.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// The whole plan: what is behind, where this week stands, and what can
/// still be changed.
class PlanPage extends StatelessWidget {
  const PlanPage({super.key});

  void save(BuildContext context, TrainingPlan plan) {
    final bloc = context.read<WorkoutBloc>();
    final state = bloc.state;
    if (state is! WorkoutLoaded) return;
    bloc.add(
      UpdatePreferencesEvent(
        state.preferences.copyWith(trainingPlan: () => plan),
      ),
    );
  }

  Future<void> pickDays(BuildContext context, TrainingPlan plan) async {
    final now = DateTime.now();
    final week = plan.weekAt(plan.weekIndexFor(now));
    final days = await DaysSheet.ask(
      context,
      weekdays: plan.profile.preferredWeekdays,
      sets: week.sets,
      repsPerSet: week.repsPerSet,
    );
    if (days == null || !context.mounted) return;
    save(context, plan.withDays(days, on: now));
  }

  Future<void> pickTarget(BuildContext context, TrainingPlan plan) async {
    final now = DateTime.now();
    final target = await TargetSheet.ask(
      context,
      best: plan.capacityForWeek(plan.weekIndexFor(now)),
      target: plan.profile.targetMaxReps,
    );
    if (target == null || !context.mounted) return;
    save(context, plan.withTarget(target, on: now));
  }

  Future<void> pickGoal(BuildContext context, TrainingPlan plan) async {
    final l10n = context.l10n;
    final goal = await ChoiceSheet.ask<TrainingGoal>(
      context,
      title: l10n.planGoal,
      options: PlanWords.goalOptions(l10n),
      chosen: plan.profile.goal,
    );
    if (goal == null || !context.mounted) return;
    final next = plan.withGoal(goal, on: DateTime.now());
    save(context, next);
    if (goal == TrainingGoal.custom) await pickTarget(context, next);
  }

  Future<void> pickLength(BuildContext context, TrainingPlan plan) async {
    final l10n = context.l10n;
    final now = DateTime.now();
    final weeks = await ChoiceSheet.ask<int>(
      context,
      title: l10n.lengthTitle,
      help: l10n.lengthHelp,
      options: PlanWords.lengthOptions(
        plan.lengthsLeft(now),
        l10n,
        endOf: (weeks) =>
            addDays(plan.startDate, weeks * DateTime.daysPerWeek - 1),
      ),
      chosen: plan.profile.durationWeeks,
    );
    if (weeks == null || !context.mounted) return;
    save(context, plan.withLength(weeks, on: now));
  }

  void test(BuildContext context) => unawaited(
    AppRoutes.push<void>(
      context,
      (_) => const CountingPage(request: CountRequest.test()),
      isFullScreen: true,
    ),
  );

  void startOver(BuildContext context, {bool offKnees = false}) => unawaited(
    AppRoutes.push<void>(
      context,
      (_) => PlanSetupPage(isReplacing: true, startsOffKnees: offKnees),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PushlogPage(
      child: BlocBuilder<WorkoutBloc, WorkoutState>(
        builder: (context, state) {
          final plan = state is WorkoutLoaded
              ? state.preferences.trainingPlan
              : null;
          if (state is! WorkoutLoaded || plan == null) {
            return const SizedBox.shrink();
          }
          final theme = AppTheme.of(context);
          final today = dateOnly(DateTime.now());
          final isFinished = plan.isFinished(today);
          final week = plan.weekIndexFor(today);
          final next = plan.sessionAfter(today);
          final profile = plan.profile;
          return PageBody(
            children: [
              PageHeader(title: l10n.planTitle),
              const SizedBox(height: 14),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Semantics(
                  header: true,
                  child: Text(
                    isFinished
                        ? l10n.planFinishedTitle
                        : l10n.planThisWeek(
                            week + 1,
                            PlanWords.session(plan, week, l10n),
                          ),
                    style: AppType.number(42, color: theme.ink, height: 1.02),
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Text(
                isFinished
                    ? l10n.planFinishedHelp
                    : PlanWords.standing(plan, l10n, on: today),
                style: AppType.body(theme.ink2),
              ),
              const SizedBox(height: 15),
              PlanWeeks(weeks: PlanWeek.of(state, plan, today: today)),
              const SizedBox(height: 12),
              const PlanKey(),
              const SizedBox(height: 10),
              Container(height: 1, color: theme.line),
              if (!isFinished) ...[
                LedgerRow(
                  label: l10n.planNext,
                  value: next == null
                      ? l10n.planNoNext
                      : l10n.planNextValue(
                          formatDay(next.date),
                          l10n.planTimes(next.sets, next.repsPerSet),
                        ),
                  quietLabel: true,
                  minHeight: 47,
                ),
                LedgerRow(
                  label: l10n.planDays,
                  value: PlanWords.days(profile.preferredWeekdays, l10n),
                  quietLabel: true,
                  minHeight: 47,
                  onTap: () => unawaited(pickDays(context, plan)),
                ),
                LedgerRow(
                  label: l10n.planTarget,
                  value: l10n.planTargetBy(
                    profile.targetMaxReps,
                    formatShortDay(plan.endDate),
                  ),
                  quietLabel: true,
                  minHeight: 47,
                  onTap: () => unawaited(pickTarget(context, plan)),
                ),
                LedgerRow(
                  label: l10n.planGoal,
                  value: PlanWords.goal(profile.goal, l10n),
                  quietLabel: true,
                  minHeight: 47,
                  onTap: () => unawaited(pickGoal(context, plan)),
                ),
                LedgerRow(
                  label: l10n.planLength,
                  value: l10n.planWeeks(profile.durationWeeks),
                  quietLabel: true,
                  minHeight: 47,
                  onTap: () => unawaited(pickLength(context, plan)),
                ),
                ActionRow(
                  icon: AppIcons.flag,
                  title: l10n.planTestNow,
                  detail: l10n.planTestNowHelp,
                  hasRule: true,
                  onTap: () => test(context),
                ),
              ],
              if (profile.isOnKnees)
                ActionRow(
                  icon: AppIcons.up,
                  title: l10n.planFullPushUps,
                  detail: l10n.planFullPushUpsHelp,
                  hasRule: true,
                  onTap: () => startOver(context, offKnees: true),
                ),
              ActionRow(
                icon: AppIcons.again,
                title: l10n.planNew,
                detail: l10n.planNewHelp,
                onTap: () => startOver(context),
              ),
            ],
          );
        },
      ),
    );
  }
}
