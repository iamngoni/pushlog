//
//  pushlog
//  day_sets.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/views/widgets/app_theme_scope.dart';
import 'package:pushlog/core/views/widgets/rep_marks_geometry.dart';
import 'package:pushlog/history/models/day_pick.dart';
import 'package:pushlog/history/views/widgets/day_set_lane.dart';
import 'package:pushlog/workout/models/data/day_log.dart';

/// The day's sets, stacked, with every rep given the same space so that a
/// shorter row is a shorter set.
class DaySets extends StatelessWidget {
  const DaySets({
    required this.log,
    required this.picked,
    required this.chosen,
    required this.onPick,
    super.key,
  });

  final DayLog log;
  final DayPick? picked;

  /// The set the buttons under this act on.
  final String? chosen;

  final ValueChanged<DayPick> onPick;

  @override
  Widget build(BuildContext context) {
    final sessions = log.sessions;
    final longest = sessions.map((session) => session.reps).reduce(math.max);
    final before = <int>[0];
    for (final session in sessions) {
      before.add(before.last + session.reps);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.block),
      // Everything inside stands on lime, in light and dark alike.
      child: AppThemeScope(
        theme: AppTheme.finished,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final geometry = RepMarksGeometry.fit(
              width: constraints.maxWidth - DaySetLane.side * 2,
              sets: [longest],
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 3,
              children: [
                for (final (index, session) in sessions.indexed)
                  DaySetLane(
                    key: ValueKey(session.id),
                    session: session,
                    number: index + 1,
                    repsBefore: before[index],
                    geometry: geometry,
                    isMarked: sessions.length > 1 && session.id == chosen,
                    picked: picked?.sessionId == session.id
                        ? picked?.rep
                        : null,
                    onPick: onPick,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
