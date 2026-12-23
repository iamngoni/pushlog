//
//  pushlog
//  plan_setup_page.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/app/app_routes.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/bottom_actions.dart';
import 'package:pushlog/core/views/widgets/confirm_sheet.dart';
import 'package:pushlog/core/views/widgets/page_header.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/core/views/widgets/pushlog_page.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/live/models/count_request.dart';
import 'package:pushlog/live/views/pages/counting_page.dart';
import 'package:pushlog/training/models/plan_draft.dart';
import 'package:pushlog/training/models/training_plan.dart';
import 'package:pushlog/training/views/widgets/best_step.dart';
import 'package:pushlog/training/views/widgets/days_step.dart';
import 'package:pushlog/training/views/widgets/plan_step.dart';
import 'package:pushlog/training/views/widgets/plan_words.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// Makes a plan in three steps: a best, some days, and a look at the result.
class PlanSetupPage extends StatefulWidget {
  const PlanSetupPage({
    this.isReplacing = false,
    this.startsOffKnees = false,
    super.key,
  });

  /// Someone who already has a plan is making another. They can go back to
  /// where they were, and what they chose last time is filled in.
  final bool isReplacing;

  /// Opens on full push-ups for someone who has been training on their
  /// knees.
  final bool startsOffKnees;

  static const int steps = 3;

  @override
  State<PlanSetupPage> createState() => _PlanSetupPageState();
}

class _PlanSetupPageState extends State<PlanSetupPage> {
  late final ValueNotifier<PlanDraft> draft = ValueNotifier(firstDraft());
  final ValueNotifier<int> step = ValueNotifier(0);

  PlanDraft firstDraft() {
    final state = context.read<WorkoutBloc>().state;
    if (!widget.isReplacing || state is! WorkoutLoaded) {
      return const PlanDraft();
    }
    final plan = state.preferences.trainingPlan;
    if (plan == null) return const PlanDraft();
    final last = PlanDraft.replacing(
      plan,
      preferences: state.preferences,
      sessions: state.sessions,
      on: DateTime.now(),
    );
    return widget.startsOffKnees && last.isOnKnees ? last.switched() : last;
  }

  @override
  void dispose() {
    draft.dispose();
    step.dispose();
    super.dispose();
  }

  Future<void> goBack() async {
    if (step.value > 0) {
      step.value--;
      return;
    }
    if (widget.isReplacing) {
      Navigator.of(context).pop();
      return;
    }
    // Nothing is behind the first step but the way in.
    final l10n = context.l10n;
    final auth = context.read<AuthCubit>();
    final isLeaving = await ConfirmSheet.ask(
      context,
      title: l10n.leaveSetupTitle,
      message: l10n.leaveSetupHelp,
      confirmLabel: l10n.signOut,
      losesSomething: false,
    );
    if (isLeaving) await auth.signOut();
  }

  Future<void> test() async {
    final reps = await AppRoutes.push<int>(
      context,
      (_) => const CountingPage(request: CountRequest.baseline()),
      isFullScreen: true,
    );
    if (reps == null || reps < 1 || !mounted) return;
    draft.value = draft.value.withBest(
      math.min(reps, 999),
      isMeasured: true,
    );
  }

  void finish() {
    final bloc = context.read<WorkoutBloc>();
    final state = bloc.state;
    if (state is! WorkoutLoaded) return;
    final chosen = draft.value;
    bloc.add(
      UpdatePreferencesEvent(
        state.preferences.copyWith(
          remindersEnabled: chosen.remindersEnabled,
          reminderHour: chosen.reminderHour,
          reminderMinute: chosen.reminderMinute,
          trainingPlan: () => chosen.toPlan(DateTime.now()),
        ),
      ),
    );
    // The first plan opens the tabs by itself.
    if (widget.isReplacing) Navigator.of(context).pop();
  }

  void goOn() {
    if (step.value == PlanSetupPage.steps - 1) {
      finish();
    } else {
      step.value++;
    }
  }

  String startLabel(TrainingPlan plan, DateTime today) {
    final l10n = context.l10n;
    if (plan.isTrainingDay(today)) {
      return l10n.planStartToday(PlanWords.session(plan, 0, l10n));
    }
    final first = plan.sessionAfter(today);
    return first == null
        ? l10n.done
        : l10n.planStartOn(
            formatDayName(first.date),
            PlanWords.session(plan, first.weekIndex, l10n),
          );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([draft, step]),
      builder: (context, _) {
        final theme = AppTheme.of(context);
        final l10n = context.l10n;
        final chosen = draft.value;
        final index = step.value;
        final today = dateOnly(DateTime.now());
        final plan = chosen.toPlan(DateTime.now());
        final (label, note) = switch (index) {
          0 => (l10n.bestIsMine(chosen.best), l10n.stopIfItHurts),
          1 => (l10n.showMyPlan, null),
          _ => (
            startLabel(plan, today),
            widget.isReplacing
                ? l10n.planReplaces
                : l10n.planNoPromise(plan.profile.targetMaxReps),
          ),
        };
        return PopScope(
          canPop: index == 0,
          onPopInvokedWithResult: (hasPopped, _) {
            if (!hasPopped) unawaited(goBack());
          },
          child: PushlogPage(
            bottom: BottomActions(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PushlogButton(
                    label: label,
                    onPressed: index == 1 && !chosen.hasEnoughDays
                        ? null
                        : goOn,
                  ),
                  if (note != null) ...[
                    const SizedBox(height: 13),
                    Text(
                      note,
                      textAlign: TextAlign.center,
                      style: AppType.note(theme.ink2),
                    ),
                  ],
                ],
              ),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppLayout.side,
                  ),
                  child: PageHeader(
                    title: l10n.setupStep(index + 1, PlanSetupPage.steps),
                    isStep: true,
                    onBack: () => unawaited(goBack()),
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: AppMotion.duration(context, AppMotion.base),
                    switchInCurve: AppMotion.settle,
                    switchOutCurve: AppMotion.exit,
                    child: KeyedSubtree(
                      key: ValueKey(index),
                      child: switch (index) {
                        0 => BestStep(
                          draft: chosen,
                          onChanged: (next) => draft.value = next,
                          onTest: () => unawaited(test()),
                        ),
                        1 => DaysStep(
                          draft: chosen,
                          onChanged: (next) => draft.value = next,
                        ),
                        _ => PlanStep(
                          draft: chosen,
                          plan: plan,
                          onChanged: (next) => draft.value = next,
                        ),
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
