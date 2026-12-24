//
//  pushlog
//  day_total.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';
import 'package:pushlog/core/views/widgets/fitting_text.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/live/views/widgets/effort_picker.dart';
import 'package:pushlog/workout/models/data/day_log.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';

/// Which day, how many, and how it was done.
class DayTotal extends StatelessWidget {
  const DayTotal({
    required this.day,
    required this.log,
    required this.reps,
    super.key,
  });

  final DateTime day;
  final DayLog log;

  /// Can be more than the sets add up to, for a day from an older version.
  final int reps;

  String? sourceFor(AppLocalizations l10n) {
    if (log.sessions.isEmpty) return null;
    final byCamera = log.sessions.where(
      (session) => session.source == WorkoutSource.live,
    );
    if (byCamera.isEmpty) return l10n.dayByHand;
    return byCamera.length == log.sessions.length
        ? l10n.dayByCamera
        : l10n.dayMixed;
  }

  /// "3 sets in 9 min 12 s". Without the time when sets were typed in
  /// hours apart, where it would say nothing about the push-ups.
  String setsFor(AppLocalizations l10n) {
    final sets = log.sessions.length;
    final isTimed = log.sessions.every((session) => session.duration != null);
    if (!isTimed || log.span.inHours >= 2) return l10n.daySets(sets);
    return l10n.daySetsIn(sets, formatExactLength(log.span, l10n));
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final source = sourceFor(l10n);
    final effort = log.effort;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: FittingText(
                  [formatDay(day), formatDayBrief(day)],
                  style: AppType.section(theme.ink),
                ),
              ),
            ),
            if (source != null) ...[
              const SizedBox(width: 12),
              Text(source, style: AppType.meta(theme.ink2)),
            ],
          ],
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomLeft,
                child: BigNumber(
                  formatCount(reps),
                  size: 150,
                  spacing: -3,
                  color: theme.ink,
                  semanticsLabel: l10n.addByHandValue(reps),
                ),
              ),
            ),
            if (log.sessions.isNotEmpty) ...[
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    setsFor(l10n),
                    style: AppType.row(theme.ink, weight: FontWeight.w600),
                  ),
                  if (effort != null)
                    Text(
                      l10n.dayEffort(EffortPicker.valueFor(effort, l10n)),
                      style: AppType.meta(theme.ink2),
                    ),
                ],
              ),
            ],
          ],
        ),
      ],
    );
  }
}
