//
//  pushlog
//  done_set.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/views/widgets/rep_marks.dart';
import 'package:pushlog/core/views/widgets/rep_marks_geometry.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// A finished set, standing straight on the lime page.
class DoneSet extends StatelessWidget {
  const DoneSet({
    required this.reps,
    required this.places,
    this.isExtra = false,
    super.key,
  });

  final List<RepMark> reps;

  /// Reps in a full set. A shorter row of extras keeps the same spacing.
  final int places;

  /// Past the plan. The line under it stops where the reps do.
  final bool isExtra;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final geometry = RepMarksGeometry.fit(
          width: constraints.maxWidth,
          sets: [places],
        );
        final last = math.max(0, reps.length - 1);
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: isExtra
                  ? geometry.xOf(last) + geometry.markWidth
                  : double.infinity,
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: theme.ink, width: 2)),
              ),
              child: RepMarks.single(
                reps: reps,
                height: 46,
                pitch: geometry.pitch,
                markWidth: geometry.markWidth,
              ),
            ),
          ),
        );
      },
    );
  }
}
