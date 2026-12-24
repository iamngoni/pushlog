//
//  pushlog
//  today_done.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/today/models/day_outlook.dart';
import 'package:pushlog/today/views/widgets/done_set.dart';

/// Today once every planned rep is in: one number, and the marks it is made
/// of.
class TodayDone extends StatelessWidget {
  const TodayDone({required this.outlook, required this.maxHeight, super.key});

  final DayOutlook outlook;

  /// Room for the number. Smaller phones get a smaller one, so that the
  /// sets under it stay on the screen.
  final double maxHeight;

  static const double size = 440;

  /// Sets further apart than this were fitted in around the day, and how long
  /// that took says nothing.
  static const Duration spreadOut = Duration(hours: 1);

  String summary(BuildContext context) {
    final l10n = context.l10n;
    final stretch = outlook.stretch;
    if (stretch == null) return l10n.doneSummaryPlain;
    final sets = outlook.session!.sets;
    final took = stretch.ended.difference(stretch.began);
    if (took < spreadOut) {
      return l10n.doneSummary(sets, formatLength(took, l10n));
    }
    return l10n.doneSummaryAcross(
      sets,
      formatClock(context, stretch.began),
      formatClock(context, stretch.ended),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final perSet = outlook.session!.repsPerSet;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: math.max(120, maxHeight)),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: BigNumber(
              '${outlook.reps}',
              size: size,
              spacing: -11,
              color: theme.ink,
              semanticsLabel: l10n.repsLoggedToday('${outlook.reps}'),
            ),
          ),
        ),
        const SizedBox(height: 9),
        Semantics(
          header: true,
          child: Text(
            l10n.doneForToday,
            style: AppType.number(38, color: theme.ink),
          ),
        ),
        const SizedBox(height: 3),
        Text(summary(context), style: AppType.body(theme.ink2)),
        const SizedBox(height: 14),
        for (final lane in outlook.lanes)
          DoneSet(reps: lane.done, places: perSet),
        for (var from = 0; from < outlook.extras.length; from += perSet)
          DoneSet(
            reps: outlook.extras.skip(from).take(perSet).toList(),
            places: perSet,
            isExtra: true,
          ),
      ],
    );
  }
}
