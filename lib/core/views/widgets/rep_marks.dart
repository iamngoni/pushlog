//
//  pushlog
//  rep_marks.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/views/widgets/rep_marks_geometry.dart';
import 'package:pushlog/core/views/widgets/rep_marks_painter.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// A row of reps, one mark each.
///
/// Fills the width it is given. Pass [pitch] to give every rep the same
/// space instead, when several rows are being compared and a longer row has
/// to mean more reps.
class RepMarks extends StatelessWidget {
  const RepMarks({
    required this.sets,
    required this.height,
    this.pitch,
    this.markWidth,
    this.setGap = 0,
    this.color,
    this.byHandColor,
    this.toGoColor,
    this.flatHeight = 0.5,
    this.tickHeight = 4,
    this.picked,
    this.newest,
    this.newestColor,
    this.growth,
    super.key,
  });

  /// One set on its own.
  RepMarks.single({
    required List<RepMark> reps,
    required double height,
    double? pitch,
    double? markWidth,
    Color? color,
    Color? byHandColor,
    Color? toGoColor,
    double flatHeight = 0.5,
    double tickHeight = 4,
    int? picked,
    int? newest,
    Color? newestColor,
    Animation<double>? growth,
    Key? key,
  }) : this(
         sets: [reps],
         height: height,
         pitch: pitch,
         markWidth: markWidth,
         color: color,
         byHandColor: byHandColor,
         toGoColor: toGoColor,
         flatHeight: flatHeight,
         tickHeight: tickHeight,
         picked: picked,
         newest: newest,
         newestColor: newestColor,
         growth: growth,
         key: key,
       );

  final List<List<RepMark>> sets;
  final double height;
  final double? pitch;
  final double? markWidth;
  final double setGap;
  final Color? color;
  final Color? byHandColor;
  final Color? toGoColor;
  final double flatHeight;
  final double tickHeight;
  final int? picked;
  final int? newest;
  final Color? newestColor;
  final Animation<double>? growth;

  RepMarksGeometry geometryFor(double width) {
    final counts = [for (final set in sets) set.length];
    final fixed = pitch;
    if (fixed == null) {
      return RepMarksGeometry.fit(width: width, sets: counts, setGap: setGap);
    }
    return RepMarksGeometry(
      sets: counts,
      pitch: fixed,
      markWidth: markWidth ?? fixed * 0.46,
      setGap: setGap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    // Whatever these marks belong to already says how many there are.
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final geometry = geometryFor(constraints.maxWidth);
            return CustomPaint(
              size: Size(
                constraints.maxWidth.isFinite
                    ? constraints.maxWidth
                    : geometry.width,
                height,
              ),
              painter: RepMarksPainter(
                reps: [for (final set in sets) ...set],
                geometry: geometry,
                color: color ?? theme.onLime,
                byHandColor: byHandColor ?? theme.hand,
                toGoColor: toGoColor ?? theme.slotMark,
                flatHeight: flatHeight,
                tickHeight: tickHeight,
                picked: picked,
                pickedColor: theme.blue,
                newest: newest,
                newestColor: newestColor,
                growth: growth,
              ),
            );
          },
        ),
      ),
    );
  }
}
