import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/app/app_routes.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/rep_lane_geometry.dart';
import 'package:pushlog/core/views/widgets/shrinking_text.dart';
import 'package:pushlog/core/views/widgets/square_button.dart';
import 'package:pushlog/history/models/month_summary.dart';
import 'package:pushlog/history/views/widgets/day_row.dart';
import 'package:pushlog/history/views/widgets/day_sheet.dart';
import 'package:pushlog/history/views/widgets/month_total.dart';
import 'package:pushlog/history/views/widgets/rest_rows.dart';
import 'package:pushlog/history/views/widgets/weight_link.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/weight/views/pages/weight_page.dart';
import 'package:pushlog/workout/models/data/day_log.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// Every day of a month, one lane each.
class HistoryPage extends StatefulWidget {
  const HistoryPage({required this.day, super.key});

  final DateTime day;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late final ValueNotifier<DateTime> month = ValueNotifier(
    DateTime(widget.day.year, widget.day.month),
  );

  @override
  void didUpdateWidget(HistoryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Someone looking at this month when it ended wants the new one.
    final before = DateTime(oldWidget.day.year, oldWidget.day.month);
    if (month.value == before) {
      month.value = DateTime(widget.day.year, widget.day.month);
    }
  }

  @override
  void dispose() {
    month.dispose();
    super.dispose();
  }

  DateTime get thisMonth => DateTime(widget.day.year, widget.day.month);

  /// The first day there is anything to show for: the first reps, or the day
  /// the plan began.
  DateTime firstDay(WorkoutLoaded state) {
    final days = state.dayTotals.keys.toList()..sort();
    final first = days.isEmpty ? null : DateTime.tryParse(days.first);
    final start = state.preferences.trainingPlan?.startDate;
    return dateOnly(
      [?first, ?start, widget.day].reduce((a, b) => a.isBefore(b) ? a : b),
    );
  }

  /// Reps kept only as a day's total have no marks of their own.
  List<List<RepMark>> setsOn(DayLog? log, int reps) {
    final known = log?.reps ?? 0;
    return [
      if (log != null)
        for (final session in log.sessions) session.marks,
      if (reps > known) List.filled(reps - known, RepMark.counted),
    ];
  }

  void openDay(DateTime day) => unawaited(
    AppRoutes.sheet<void>(context, (_) => DaySheet(day: day)),
  );

  void openWeight() => unawaited(
    AppRoutes.push<void>(context, (_) => const WeightPage()),
  );

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkoutBloc, WorkoutState>(
      builder: (context, state) {
        if (state is! WorkoutLoaded) return const SizedBox.shrink();
        return ValueListenableBuilder<DateTime>(
          valueListenable: month,
          builder: (context, shown, _) => buildMonth(context, state, shown),
        );
      },
    );
  }

  Widget buildMonth(BuildContext context, WorkoutLoaded state, DateTime shown) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final first = firstDay(state);
    final firstMonth = DateTime(first.year, first.month);
    final summary = MonthSummary.of(shown, state.dayTotals);
    final logs = DayLog.group(state.sessions);

    final monthEnd = DateTime(shown.year, shown.month + 1, 0);
    final last = widget.day.isBefore(monthEnd) ? widget.day : monthEnd;
    final from = first.isAfter(shown) ? first : shown;
    final days = [
      for (var day = last; !day.isBefore(from); day = addDays(day, -1)) day,
    ];
    final plan = state.preferences.trainingPlan;
    final startsHere =
        plan != null &&
        plan.startDate.year == shown.year &&
        plan.startDate.month == shown.month;

    int toGoOn(DateTime day) {
      if (!isSameDay(day, widget.day) || plan == null) return 0;
      final target = plan.sessionFor(day).totalReps;
      return math.max(0, target - state.countOn(day));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.maxWidth -
            AppLayout.side * 2 -
            DayRow.labelWidth -
            DayRow.numberWidth;
        // One scale for the whole month, set by its longest day.
        var pitch = DayRow.widestPitch;
        for (final day in days) {
          final reps = state.countOn(day);
          final toGo = toGoOn(day);
          if (reps + toGo < 2) continue;
          final geometry = RepLaneGeometry.of(
            width: width,
            sets: [
              for (final set in setsOn(logs[dayKeyOf(day)], reps)) set.length,
            ],
            toGo: toGo,
            pitch: DayRow.widestPitch,
            markWidth: DayRow.markWidth,
            side: DayRow.side,
            setGap: DayRow.setGap,
            isFullWidth: false,
          );
          pitch = math.min(pitch, geometry.marks.pitch);
        }

        final rows = <Widget>[];
        var resting = <DateTime>[];
        void closeRest() {
          if (resting.isEmpty) return;
          rows.add(RestRows(days: resting));
          resting = [];
        }

        for (final day in days) {
          final reps = state.countOn(day);
          final isToday = isSameDay(day, widget.day);
          if (reps == 0 && !(isToday && toGoOn(day) > 0)) {
            resting.add(day);
            continue;
          }
          closeRest();
          rows.add(
            DayRow(
              day: day,
              isToday: isToday,
              sets: setsOn(logs[dayKeyOf(day)], reps),
              reps: reps,
              toGo: toGoOn(day),
              pitch: pitch,
              onTap: reps == 0 ? null : () => openDay(day),
            ),
          );
        }
        closeRest();

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppLayout.side,
            2,
            AppLayout.side,
            20,
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    liveRegion: true,
                    child: ShrinkingText(
                      formatMonth(shown, now: widget.day),
                      style: AppType.number(40, color: theme.ink),
                    ),
                  ),
                ),
                SquareButton(
                  icon: AppIcons.left,
                  label: l10n.previousMonth,
                  onPressed: shown.isAfter(firstMonth)
                      ? () => month.value = DateTime(
                          shown.year,
                          shown.month - 1,
                        )
                      : null,
                ),
                const SizedBox(width: 8),
                SquareButton(
                  icon: AppIcons.right,
                  label: l10n.nextMonth,
                  onPressed: shown.isBefore(thisMonth)
                      ? () => month.value = DateTime(
                          shown.year,
                          shown.month + 1,
                        )
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 14),
            MonthTotal(
              summary: summary,
              isThisMonth: shown == thisMonth,
              hasHistory: state.dayTotals.isNotEmpty,
            ),
            const SizedBox(height: 10),
            WeightLink(day: widget.day, onOpen: openWeight),
            const SizedBox(height: 11),
            ...rows,
            if (startsHere) ...[
              const SizedBox(height: 10),
              Text(
                l10n.historyPlanStarted(formatDay(plan.startDate)),
                style: AppType.note(theme.ink2),
              ),
            ],
          ],
        );
      },
    );
  }
}
