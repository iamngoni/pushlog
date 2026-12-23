//
//  pushlog
//  today_rest.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/today/models/day_outlook.dart';
import 'package:pushlog/today/models/day_stage.dart';
import 'package:pushlog/today/views/widgets/next_step.dart';
import 'package:pushlog/today/views/widgets/week_lane.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// A day with nothing planned: the week so far, and what comes next.
class TodayRest extends StatelessWidget {
  const TodayRest({required this.outlook, super.key});

  final DayOutlook outlook;

  String leadIn(AppLocalizations l10n) {
    if (outlook.stage == DayStage.planFinished) {
      return l10n.planFinishedLead(outlook.plan!.profile.durationWeeks);
    }
    return outlook.reps == 0
        ? l10n.restLead
        : l10n.restLeadWithReps(outlook.reps);
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final state = context.watch<WorkoutBloc>().state;
    if (state is! WorkoutLoaded) return const SizedBox.shrink();

    final day = outlook.day;
    final plan = outlook.plan;
    final isFinished = outlook.stage == DayStage.planFinished;
    final monday = mondayOf(day);
    final trained = [
      for (var index = 0; index < day.weekday; index++)
        if (state.countOn(addDays(monday, index)) > 0) addDays(monday, index),
    ];
    final next = isFinished ? null : plan?.sessionAfter(day);
    final longest = [
      for (final date in trained) state.countOn(date),
      if (next != null) next.totalReps,
    ].fold(0, math.max);
    final planned = state.plannedSessionsThisWeek;

    return LayoutBuilder(
      builder: (context, constraints) {
        final room =
            constraints.maxWidth -
            WeekLane.labelWidth -
            WeekLane.numberWidth -
            14;
        final pitch = longest < 2
            ? WeekLane.widestPitch
            : math.min(WeekLane.widestPitch, room / longest);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 32),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Semantics(
                header: true,
                child: BigNumber(
                  isFinished ? l10n.planFinishedTitle : l10n.restDay,
                  size: 236,
                  spacing: -3,
                  color: theme.ink,
                ),
              ),
            ),
            const SizedBox(height: 2),
            NextStep(lead: leadIn(l10n)),
            const SizedBox(height: 5),
            if (isFinished)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  l10n.planFinishedHelp,
                  style: AppType.body(theme.ink2),
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    l10n.restWeekReps(formatCount(state.weekCount)),
                    style: AppType.row(theme.ink, weight: FontWeight.w600),
                  ),
                ),
                if (planned > 0)
                  Text(
                    l10n.restWeekSessions(state.sessionsDoneThisWeek, planned),
                    style: AppType.meta(theme.ink2),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            for (final date in trained) ...[
              WeekLane(
                day: date,
                marks: state.marksOn(date),
                reps: state.countOn(date),
                pitch: pitch,
              ),
              const SizedBox(height: 6),
            ],
            if (next != null) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.restNext(
                        formatDayName(next.date),
                        l10n.setsOf(next.sets, next.repsPerSet),
                      ),
                      style: AppType.row(theme.ink, weight: FontWeight.w600),
                    ),
                  ),
                  if (next.isAssessmentWeek) ...[
                    Icon(AppIcons.flag, size: 15, color: theme.ink),
                    const SizedBox(width: 8),
                    Text(l10n.testWeek, style: AppType.meta(theme.ink2)),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              WeekLane(
                day: next.date,
                marks: const [],
                reps: 0,
                toGo: next.totalReps,
                pitch: pitch,
              ),
            ],
          ],
        );
      },
    );
  }
}
