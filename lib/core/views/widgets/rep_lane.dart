//
//  pushlog
//  rep_lane.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/views/widgets/rep_lane_geometry.dart';
import 'package:pushlog/core/views/widgets/rep_marks_painter.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// One person's reps for one day, as a filled bar with a mark for each rep.
///
/// Every rep takes the same space, so when lanes are stacked a longer one
/// always means more reps.
class RepLane extends StatelessWidget {
  const RepLane({
    required this.sets,
    required this.height,
    this.toGo = 0,
    this.pitch = 6.3,
    this.markWidth = 2.8,
    this.setGap = 0,
    this.side = 3,
    this.top = 7,
    this.radius = AppRadius.laneSmall,
    this.flatHeight = 0.7,
    this.tickHeight = 3,
    this.isMine = true,
    this.isFullWidth = true,
    super.key,
  });

  /// A lane for someone whose depth is not shared, so only the count shows.
  RepLane.count({
    required int reps,
    required double height,
    int toGo = 0,
    double pitch = 6.3,
    double markWidth = 2.8,
    double side = 3,
    double top = 7,
    double radius = AppRadius.laneSmall,
    double flatHeight = 0.7,
    double tickHeight = 3,
    bool isMine = false,
    bool isFullWidth = true,
    Key? key,
  }) : this(
         sets: [List.filled(reps, RepMark.counted)],
         height: height,
         toGo: toGo,
         pitch: pitch,
         markWidth: markWidth,
         side: side,
         top: top,
         radius: radius,
         flatHeight: flatHeight,
         tickHeight: tickHeight,
         isMine: isMine,
         isFullWidth: isFullWidth,
         key: key,
       );

  final List<List<RepMark>> sets;
  final double height;

  /// Reps drawn as ticks after the finished ones.
  final int toGo;

  /// The most space one rep is given. Shrinks to fit a long day.
  final double pitch;
  final double markWidth;
  final double setGap;

  /// Between the ends of the lane and its first and last mark.
  final double side;

  /// Above the deepest possible rep.
  final double top;
  final double radius;
  final double flatHeight;
  final double tickHeight;

  /// Lime is only ever yours.
  final bool isMine;

  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final duration = AppMotion.duration(context, AppMotion.base);
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final geometry = RepLaneGeometry.of(
              width: constraints.maxWidth,
              sets: [for (final set in sets) set.length],
              toGo: toGo,
              pitch: pitch,
              markWidth: markWidth,
              side: side,
              setGap: setGap,
              isFullWidth: isFullWidth,
            );
            return Align(
              alignment: Alignment.centerLeft,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: Stack(
                  children: [
                    if (geometry.trackWidth > 0)
                      ColoredBox(
                        color: theme.slot,
                        child: SizedBox(
                          width: geometry.trackWidth,
                          height: height,
                        ),
                      ),
                    AnimatedContainer(
                      duration: duration,
                      curve: AppMotion.settle,
                      width: geometry.fillWidth,
                      height: height,
                      color: isMine ? theme.lime : theme.other,
                    ),
                    Positioned(
                      left: side,
                      top: top,
                      child: CustomPaint(
                        size: Size(geometry.marks.width, height - top),
                        painter: RepMarksPainter(
                          reps: [
                            for (final set in sets) ...set,
                            for (var rep = 0; rep < toGo; rep++) RepMark.toGo,
                          ],
                          geometry: geometry.marks,
                          color: isMine ? theme.onLime : theme.otherMark,
                          byHandColor: isMine ? theme.hand : theme.otherMark,
                          toGoColor: theme.slotMark,
                          flatHeight: flatHeight,
                          tickHeight: tickHeight,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
