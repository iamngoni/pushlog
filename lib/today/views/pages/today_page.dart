import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/app/app_routes.dart';
import 'package:pushlog/core/configs/app_haptics.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/views/widgets/action_row.dart';
import 'package:pushlog/core/views/widgets/button_tone.dart';
import 'package:pushlog/core/views/widgets/notice.dart';
import 'package:pushlog/core/views/widgets/page_body.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/core/views/widgets/pushlog_tab.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/live/models/count_request.dart';
import 'package:pushlog/live/views/pages/counting_page.dart';
import 'package:pushlog/today/models/day_outlook.dart';
import 'package:pushlog/today/models/day_stage.dart';
import 'package:pushlog/today/views/widgets/add_reps_sheet.dart';
import 'package:pushlog/today/views/widgets/today_done.dart';
import 'package:pushlog/today/views/widgets/today_header.dart';
import 'package:pushlog/today/views/widgets/today_race.dart';
import 'package:pushlog/today/views/widgets/today_rest.dart';
import 'package:pushlog/today/views/widgets/today_training.dart';
import 'package:pushlog/training/views/pages/plan_page.dart';
import 'package:pushlog/training/views/pages/plan_setup_page.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// What to do now, how today has gone, and who is ahead.
class TodayPage extends StatefulWidget {
  const TodayPage({required this.day, required this.onOpenTab, super.key});

  final DateTime day;
  final ValueChanged<PushlogTab> onOpenTab;

  /// The height the page was drawn for. Shorter screens get shorter sets,
  /// so the button under them stays in reach.
  static const double roomy = 728;
  static const double tallestRow = 96;
  static const double shortestRow = 68;

  static double rowHeightFor(double height, {required int sets}) {
    if (sets <= 0) return 88;
    return (88 + (height - roomy) / sets).clamp(shortestRow, tallestRow);
  }

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  /// Reps chosen with the handle and not saved yet.
  final ValueNotifier<int> adding = ValueNotifier(0);

  @override
  void didUpdateWidget(TodayPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.day != widget.day) adding.value = 0;
  }

  @override
  void dispose() {
    adding.dispose();
    super.dispose();
  }

  WorkoutBloc get bloc => context.read<WorkoutBloc>();

  void log(int reps) {
    adding.value = 0;
    bloc.add(AddManualRepsEvent(reps));
  }

  void count(CountRequest request) {
    adding.value = 0;
    unawaited(
      AppRoutes.push<void>(
        context,
        (_) => CountingPage(request: request),
        isFullScreen: true,
      ),
    );
  }

  void openPlan() => unawaited(
    AppRoutes.push<void>(context, (_) => const PlanPage()),
  );

  void openExtra(DayOutlook outlook) => unawaited(
    AppRoutes.sheet<void>(
      context,
      (_) => AddRepsSheet(
        repsToday: outlook.reps,
        onAdd: log,
        onCount: () => count(const CountRequest.extra()),
      ),
    ),
  );

  void makeNewPlan() => unawaited(
    AppRoutes.push<void>(
      context,
      (_) => const PlanSetupPage(isReplacing: true),
    ),
  );

  /// Says what was added, and leaves a way back out of it for a few seconds.
  void announce(WorkoutLoaded state) {
    final undo = state.pendingUndo;
    if (undo == null) return;
    final l10n = context.l10n;
    final outlook = DayOutlook.of(state, widget.day);
    final hasJustFinished =
        outlook.stage == DayStage.done &&
        outlook.reps - undo.reps < outlook.target;
    if (hasJustFinished) AppHaptics.celebrate();
    Notice.show(
      context,
      l10n.repsLogged(undo.reps),
      detail: outlook.stage == DayStage.training || hasJustFinished
          ? l10n.repsLoggedDetail(outlook.left)
          : l10n.repsLoggedToday('${outlook.reps}'),
      actionLabel: l10n.undo,
      onAction: () => bloc.add(const UndoLastEntryEvent()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WorkoutBloc, WorkoutState>(
      // Only a new entry is news. An undo or a backup is not.
      listenWhen: (previous, current) {
        if (previous is! WorkoutLoaded || current is! WorkoutLoaded) {
          return false;
        }
        final added = current.pendingUndo?.sessionId;
        return added != null && added != previous.pendingUndo?.sessionId;
      },
      listener: (_, state) {
        if (state is WorkoutLoaded) announce(state);
      },
      builder: (context, state) {
        if (state is! WorkoutLoaded) return const SizedBox.shrink();
        final outlook = DayOutlook.of(state, widget.day);
        return AnimatedSwitcher(
          duration: AppMotion.duration(context, AppMotion.deliberate),
          switchInCurve: AppMotion.settle,
          switchOutCurve: AppMotion.exit,
          child: KeyedSubtree(
            key: ValueKey(outlook.stage),
            child: LayoutBuilder(
              builder: (context, constraints) =>
                  buildDay(outlook, constraints.maxHeight),
            ),
          ),
        );
      },
    );
  }

  Widget buildDay(DayOutlook outlook, double height) {
    final header = TodayHeader(
      day: widget.day,
      plan: outlook.plan,
      onOpenPlan: openPlan,
    );
    final testRow = ActionRow(
      icon: AppIcons.flag,
      title: context.l10n.testDueAction,
      detail: context.l10n.testDueHelp,
      onTap: () => count(const CountRequest.test()),
    );
    void openFriends() => widget.onOpenTab(PushlogTab.friends);

    switch (outlook.stage) {
      case DayStage.training:
        return ValueListenableBuilder<int>(
          valueListenable: adding,
          builder: (context, reps, _) {
            final chosen = math.min(reps, outlook.left);
            return PageBody(
              footer: TodayRace(
                outlook: outlook,
                adding: chosen,
                onOpen: openFriends,
              ),
              children: [
                header,
                const SizedBox(height: 15),
                TodayTraining(
                  outlook: outlook,
                  adding: chosen,
                  rowHeight: TodayPage.rowHeightFor(
                    height,
                    sets: outlook.lanes.length,
                  ),
                  onAddingChanged: (next) => adding.value = next,
                  onLog: log,
                  onCount: () => count(
                    CountRequest.set(
                      number: outlook.current?.number ?? 1,
                      target: outlook.current?.left ?? 0,
                    ),
                  ),
                ),
                if (outlook.isTestDue && chosen == 0) testRow,
              ],
            );
          },
        );
      case DayStage.done:
        return PageBody(
          bottom: 26,
          footerGap: 10,
          footer: TodayRace(
            outlook: outlook,
            onOpen: openFriends,
            onExtra: () => openExtra(outlook),
          ),
          children: [
            header,
            TodayDone(outlook: outlook, maxHeight: height * 0.425),
            if (outlook.isTestDue) testRow,
          ],
        );
      case DayStage.rest:
        return PageBody(
          footer: PushlogButton(
            label: context.l10n.addExtraReps,
            tone: ButtonTone.quiet,
            onPressed: () => openExtra(outlook),
          ),
          children: [
            header,
            TodayRest(outlook: outlook),
            if (outlook.isTestDue) testRow,
          ],
        );
      case DayStage.planFinished:
        return PageBody(
          footer: Column(
            children: [
              PushlogButton(
                label: context.l10n.makeNewPlan,
                onPressed: makeNewPlan,
              ),
              const SizedBox(height: 10),
              PushlogButton(
                label: context.l10n.addExtraReps,
                tone: ButtonTone.quiet,
                onPressed: () => openExtra(outlook),
              ),
            ],
          ),
          children: [
            header,
            TodayRest(outlook: outlook),
          ],
        );
    }
  }
}
