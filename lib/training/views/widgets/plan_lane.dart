//
//  pushlog
//  plan_lane.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/views/widgets/rep_marks_geometry.dart';
import 'package:pushlog/core/views/widgets/rep_marks_painter.dart';
import 'package:pushlog/training/models/plan_week.dart';
import 'package:pushlog/workout/models/data/rep_kind.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// One session of a week, with a place for every rep and a gap between its
/// sets. As wide as the session is long, so a plan's weeks make a slope.
class PlanLane extends StatelessWidget {
  const PlanLane({
    required this.week,
    required this.height,
    required this.pitch,
    this.isStart = false,
    this.radius = AppRadius.laneTiny,
    super.key,
  });

  final PlanWeek week;
  final double height;
  final double pitch;

  /// The week a new plan begins with, before anything has been done.
  final bool isStart;

  final double radius;

  static const double side = 4;
  static const double top = 4;
  static const double setGap = 4;

  /// The space each rep is given when there is enough of it.
  static const double widestPitch = 3.62;
  static const double markShare = 0.525;

  static RepMarksGeometry geometryOf(PlanWeek week, double pitch) =>
      RepMarksGeometry(
        sets: List.filled(week.sets, week.repsPerSet),
        pitch: pitch,
        markWidth: pitch * markShare,
        setGap: setGap,
      );

  static double widthOf(PlanWeek week, double pitch) =>
      geometryOf(week, pitch).width + side * 2;

  /// The most space each rep can have in a lane no wider than [room].
  static double pitchFor(PlanWeek week, double room) {
    final gaps = (week.sets - 1) * setGap + side * 2;
    return ((room - gaps) / (week.total - 1 + markShare)).clamp(
      0.1,
      widestPitch,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final geometry = geometryOf(week, pitch);
    final width = geometry.width + side * 2;
    final marks = isStart
        ? List.filled(week.total, RepMark.counted)
        : week.marks;
    final done = marks.where((mark) => mark.kind != RepKind.toGo).length;
    final double fill;
    if (isStart || done == 0) {
      fill = 0;
    } else if (done >= week.total) {
      fill = width;
    } else {
      fill =
          side +
          (geometry.xOf(done - 1) + geometry.markWidth + geometry.xOf(done)) /
              2;
    }
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          width: width,
          height: height,
          child: ColoredBox(
            color: isStart ? theme.act : theme.slot,
            child: Stack(
              children: [
                AnimatedContainer(
                  duration: AppMotion.duration(context, AppMotion.base),
                  curve: AppMotion.settle,
                  width: fill,
                  height: height,
                  color: theme.lime,
                ),
                Positioned(
                  left: side,
                  top: top,
                  child: CustomPaint(
                    size: Size(geometry.width, height - top),
                    painter: RepMarksPainter(
                      reps: marks,
                      geometry: geometry,
                      color: isStart ? theme.onAct : theme.onLime,
                      byHandColor: theme.hand,
                      toGoColor: theme.slotMark,
                      flatHeight: 0.6,
                      tickHeight: 5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
