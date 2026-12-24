//
//  pushlog
//  counting_view.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/app/app_routes.dart';
import 'package:pushlog/core/configs/app_haptics.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/views/widgets/app_theme_scope.dart';
import 'package:pushlog/core/views/widgets/confirm_sheet.dart';
import 'package:pushlog/core/views/widgets/notice.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/live/models/count_request.dart';
import 'package:pushlog/live/models/counting_step.dart';
import 'package:pushlog/live/state/counting/counting_bloc.dart';
import 'package:pushlog/live/views/widgets/camera_problem_view.dart';
import 'package:pushlog/live/views/widgets/live_count.dart';
import 'package:pushlog/live/views/widgets/position_view.dart';
import 'package:pushlog/live/views/widgets/set_review.dart';
import 'package:pushlog/platform/health/health_app.dart';
import 'package:pushlog/training/models/best_test.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// Shows whichever step the set has reached, and sees it safely out.
class CountingView extends StatefulWidget {
  const CountingView({required this.request, super.key});

  final CountRequest request;

  @override
  State<CountingView> createState() => _CountingViewState();
}

class _CountingViewState extends State<CountingView>
    with WidgetsBindingObserver {
  bool isAsking = false;

  CountingBloc get bloc => context.read<CountingBloc>();

  bool get isBaseline => widget.request is CountBaseline;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
        // Nobody is doing push-ups over another app.
        bloc.add(const CountingPaused());
      case AppLifecycleState.resumed when bloc.state.problem != null:
        // They may have come back from allowing the camera.
        bloc.add(const CountingOpened());
      case _:
        break;
    }
  }

  void feel(CountingState before, CountingState now) {
    if (now.step == CountingStep.counting) {
      if (before.step != CountingStep.counting) return AppHaptics.commit();
      final target = widget.request.target;
      if (now.reps > before.reps) {
        return now.reps == target
            ? AppHaptics.celebrate()
            : AppHaptics.commit();
      }
      if (now.isDown && !before.isDown) return AppHaptics.tick();
      if (now.isFaceLost && !before.isFaceLost) return AppHaptics.warn();
    }
  }

  /// Closes this page, and any question still open on top of it. Pressing
  /// Done on the watch can answer one that was asked on the phone.
  void close([int? reps]) => AppRoutes.close(context, reps);

  void follow(CountingState state) {
    switch (state.step) {
      case CountingStep.review when isBaseline:
        close(state.reps);
      case CountingStep.saved:
        final sessionId = state.sessionId;
        if (state.isInHealth && sessionId != null) {
          context.read<WorkoutBloc>().add(MarkSessionInHealthEvent(sessionId));
        }
        if (state.isHealthExportFailed) {
          final app = healthAppName(context.l10n);
          Notice.problem(
            context,
            context.l10n.healthFailed(app),
            detail: context.l10n.healthFailedHelp(app),
          );
        }
        close();
      case CountingStep.dropped:
        close();
      case _:
        break;
    }
  }

  Future<void> leave() async {
    final state = bloc.state;
    if (!state.hasUnsavedReps) {
      bloc.add(const CountingDiscarded());
      return;
    }
    if (isAsking || state.isSaving) return;
    isAsking = true;
    if (state.step == CountingStep.counting) bloc.add(const CountingPaused());
    final l10n = context.l10n;
    final isSure = await ConfirmSheet.ask(
      context,
      title: l10n.discardTitle(state.reps),
      message: l10n.discardHelp,
      confirmLabel: l10n.discard,
      cancelLabel: l10n.keepGoing,
    );
    isAsking = false;
    if (isSure && mounted) bloc.add(const CountingDiscarded());
  }

  void save() {
    final state = bloc.state;
    final workout = context.read<WorkoutBloc>();
    final current = workout.state;
    if (current is! WorkoutLoaded || state.isSaving) return;
    final endedAt = state.endedAt ?? DateTime.now();
    workout.add(
      SaveLiveSessionEvent(
        sessionId: state.sessionId,
        reps: state.reps,
        duration: state.elapsed,
        avgRepDuration: state.timePerRep,
        manualAdjustments: state.repsByHand,
        effortScore: state.effort,
        latestHeartRate: state.heartRate?.toDouble(),
        activeCalories: state.calories,
        endedAt: endedAt,
        repMarks: state.marks,
      ),
    );
    final plan = current.preferences.trainingPlan;
    if (widget.request is CountTest && plan != null) {
      workout.add(
        UpdatePreferencesEvent(
          current.preferences.copyWith(
            trainingPlan: () => plan.withTest(
              BestTest(date: endedAt, reps: state.reps),
            ),
          ),
        ),
      );
    }
    bloc.add(CountingSaved(isHealthOn: current.preferences.healthSyncEnabled));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CountingBloc, CountingState>(
      listenWhen: (before, now) {
        feel(before, now);
        return before.step != now.step || before.isSaveAsked != now.isSaveAsked;
      },
      listener: (_, state) {
        if (state.step == CountingStep.review && state.isSaveAsked) {
          save();
        } else {
          follow(state);
        }
      },
      // Everything that moves with the camera listens for itself.
      buildWhen: (before, now) =>
          before.step != now.step ||
          before.problem != now.problem ||
          before.hasUnsavedReps != now.hasUnsavedReps,
      builder: (context, state) => PopScope(
        canPop: !state.hasUnsavedReps,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(leave());
        },
        child: switch (state.step) {
          CountingStep.opening ||
          CountingStep.position when state.problem != null => CameraProblemView(
            problem: state.problem!,
            onClose: leave,
          ),
          CountingStep.opening || CountingStep.position => PositionView(
            request: widget.request,
            onClose: leave,
          ),
          CountingStep.counting => AppThemeScope(
            theme: AppTheme.floor,
            child: LiveCount(request: widget.request),
          ),
          // A best is handed back the moment it is known.
          CountingStep.review ||
          CountingStep.saved ||
          CountingStep.dropped when isBaseline => const SizedBox.shrink(),
          CountingStep.review || CountingStep.saved => SetReview(
            request: widget.request,
            onDiscard: leave,
            onSave: save,
          ),
          CountingStep.dropped => const SizedBox.shrink(),
        },
      ),
    );
  }
}
