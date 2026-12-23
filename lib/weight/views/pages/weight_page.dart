//
//  pushlog
//  weight_page.dart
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
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/views/widgets/bottom_actions.dart';
import 'package:pushlog/core/views/widgets/page_body.dart';
import 'package:pushlog/core/views/widgets/page_header.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/core/views/widgets/pushlog_page.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/weight/models/weight_pattern.dart';
import 'package:pushlog/weight/models/weight_week.dart';
import 'package:pushlog/weight/state/weight_cubit.dart';
import 'package:pushlog/weight/state/weight_state.dart';
import 'package:pushlog/weight/views/widgets/log_weight_sheet.dart';
import 'package:pushlog/weight/views/widgets/pattern_words.dart';
import 'package:pushlog/weight/views/widgets/week_words.dart';
import 'package:pushlog/weight/views/widgets/weight_chart.dart';
import 'package:pushlog/weight/views/widgets/weight_choices.dart';
import 'package:pushlog/weight/views/widgets/weight_now.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// Body weight above the reps of the same weeks.
class WeightPage extends StatefulWidget {
  const WeightPage({super.key});

  @override
  State<WeightPage> createState() => _WeightPageState();
}

class _WeightPageState extends State<WeightPage> {
  /// The week being read, or null for the picture as a whole.
  final ValueNotifier<DateTime?> picked = ValueNotifier(null);

  @override
  void dispose() {
    picked.dispose();
    super.dispose();
  }

  void pick(WeightWeek week) =>
      picked.value = picked.value == week.start ? null : week.start;

  void log() => unawaited(
    AppRoutes.sheet<void>(context, (_) => const LogWeightSheet()),
  );

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final today = DateTime.now();
    return PushlogPage(
      bottom: BottomActions(
        child: PushlogButton(
          label: l10n.weightLog,
          icon: AppIcons.plus,
          onPressed: log,
        ),
      ),
      child: BlocBuilder<WeightCubit, WeightState>(
        builder: (context, weight) =>
            BlocSelector<WorkoutBloc, WorkoutState, Map<String, int>>(
              selector: (state) =>
                  state is WorkoutLoaded ? state.dayTotals : const {},
              builder: (context, dayTotals) {
                final weeks = WeightWeek.upTo(
                  today,
                  dayTotals: dayTotals,
                  entries: weight.entries,
                );
                final hasAnything = weeks.any(
                  (week) => week.reps > 0 || week.grams != null,
                );
                return PageBody(
                  children: [
                    PageHeader(title: l10n.weightTitle),
                    const SizedBox(height: 26),
                    WeightNow(
                      entries: weight.entries,
                      unit: weight.settings.unit,
                      day: today,
                    ),
                    if (hasAnything) ...[
                      const SizedBox(height: 13),
                      ValueListenableBuilder<DateTime?>(
                        valueListenable: picked,
                        builder: (context, start, _) {
                          final week = weeks
                              .where((week) => week.start == start)
                              .firstOrNull;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              WeightChart(
                                weeks: weeks,
                                unit: weight.settings.unit,
                                picked: week,
                                onPick: pick,
                              ),
                              const SizedBox(height: 16),
                              AnimatedSwitcher(
                                duration: AppMotion.duration(
                                  context,
                                  AppMotion.fast,
                                ),
                                layoutBuilder: (current, previous) => Stack(
                                  children: [...previous, ?current],
                                ),
                                child: week != null
                                    ? WeekWords(
                                        key: ValueKey(week.start),
                                        week: week,
                                        unit: weight.settings.unit,
                                      )
                                    : PatternWords(
                                        pattern: WeightPattern.of(weeks),
                                      ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: 15),
                    ColoredBox(
                      color: theme.line,
                      child: const SizedBox(height: 1),
                    ),
                    WeightChoices(settings: weight.settings),
                  ],
                );
              },
            ),
      ),
    );
  }
}
