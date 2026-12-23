//
//  pushlog
//  rep_lane_geometry.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:pushlog/core/views/widgets/rep_marks_geometry.dart';

/// Where a lane's marks stand, and how far its colour runs.
class RepLaneGeometry {
  const RepLaneGeometry({
    required this.marks,
    required this.fillWidth,
    required this.trackWidth,
  });

  /// Gives every rep [pitch] of space, or less when they would not fit.
  ///
  /// [toGo] reps follow the finished ones as ticks. With [isFullWidth] the
  /// empty part of the lane runs to the far edge; without it the lane ends
  /// where its reps do.
  factory RepLaneGeometry.of({
    required double width,
    required List<int> sets,
    required int toGo,
    required double pitch,
    required double markWidth,
    required double side,
    double setGap = 0,
    bool isFullWidth = true,
  }) {
    final filled = [
      for (final reps in sets)
        if (reps > 0) reps,
    ];
    final done = filled.fold<int>(0, (total, reps) => total + reps);
    final count = done + toGo;
    // Ticks carry on from the last set rather than starting a new one.
    final groups = toGo == 0
        ? filled
        : [
            ...filled.take(math.max(0, filled.length - 1)),
            (filled.isEmpty ? 0 : filled.last) + toGo,
          ];
    if (count == 0) {
      return RepLaneGeometry(
        marks: RepMarksGeometry(
          sets: const [],
          pitch: pitch,
          markWidth: markWidth,
        ),
        fillWidth: 0,
        trackWidth: isFullWidth ? width : 0,
      );
    }

    final gaps = (groups.length - 1) * setGap;
    final fitted = count == 1
        ? pitch
        : math.min(
            pitch,
            (width - side * 2 - gaps - markWidth) / (count - 1),
          );
    final space = math.max(0, fitted).toDouble();
    final marks = RepMarksGeometry(
      sets: groups,
      pitch: space,
      markWidth: pitch == 0 ? markWidth : markWidth * space / pitch,
      setGap: setGap,
    );

    double rightOf(int index) => side + marks.xOf(index) + marks.markWidth;

    final end = rightOf(count - 1) + side;
    // Less than one rep short of the edge looks like a mistake, not a gap.
    final reachesEdge = isFullWidth && width - end < pitch;
    final double fill;
    if (done == 0) {
      fill = 0;
    } else if (done < count) {
      fill = (rightOf(done - 1) + side + marks.xOf(done)) / 2;
    } else {
      fill = reachesEdge ? width : end;
    }
    return RepLaneGeometry(
      marks: marks,
      fillWidth: math.min(fill, width),
      trackWidth: isFullWidth ? width : (toGo == 0 ? 0 : math.min(end, width)),
    );
  }

  /// Measured from [RepLaneGeometry.of]'s `side`, not from the lane's edge.
  final RepMarksGeometry marks;

  /// How far the colour of finished reps runs from the left.
  final double fillWidth;

  /// How far the empty lane runs. Zero when it is not drawn.
  final double trackWidth;
}
