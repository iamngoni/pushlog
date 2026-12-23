//
//  pushlog
//  weight_chart_painter.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/weight/models/data/weight_settings.dart';
import 'package:pushlog/weight/models/weight_math.dart';
import 'package:pushlog/weight/models/weight_week.dart';
import 'package:pushlog/weight/views/widgets/weight_chart_geometry.dart';

/// Draws the weight chart. Blue is weight and lime is reps, as everywhere.
class WeightChartPainter extends CustomPainter {
  const WeightChartPainter({
    required this.geometry,
    required this.unit,
    required this.theme,
    required this.band,
    required this.marked,
    required this.isPicked,
    required this.textScaler,
  });

  final WeightChartGeometry geometry;
  final WeightUnit unit;
  final AppTheme theme;

  /// Where the highlight is, partway between two weeks while it moves.
  final double band;

  /// The week it is on, or going to.
  final int marked;

  /// Someone chose that week, rather than it being this one.
  final bool isPicked;

  final TextScaler textScaler;

  List<WeightWeek> get weeks => geometry.weeks;

  @override
  void paint(Canvas canvas, Size size) {
    paintBand(canvas);
    for (final (index, week) in weeks.indexed) {
      paintReps(canvas, index, week);
    }
    paintWeekLabels(canvas);
    paintWeight(canvas);
  }

  void paintBand(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            (band + 0.5) * geometry.pitch,
            WeightChartGeometry.height / 2,
          ),
          width: geometry.bandWidth,
          height: WeightChartGeometry.height,
        ),
        const Radius.circular(AppRadius.lane),
      ),
      Paint()..color = theme.blueSoft,
    );
  }

  void paintReps(Canvas canvas, int index, WeightWeek week) {
    const base = WeightChartGeometry.barBase;
    final x = geometry.xOf(index);
    if (week.reps == 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, base - 2), width: 14, height: 2.6),
          const Radius.circular(1.3),
        ),
        Paint()..color = theme.slotMark,
      );
      return;
    }
    final width = geometry.barWidth;
    final height = geometry.barOf(week.reps);
    final slant = math.min(width * 0.33, height * 0.6);
    final left = x - width / 2;
    final right = x + width / 2;
    final top = base - height;
    canvas
      ..drawPath(
        Path()..addPolygon([
          Offset(left, base),
          Offset(left, top + slant),
          Offset(right, top),
          Offset(right, base),
        ], true),
        Paint()..color = theme.lime,
      )
      ..drawPath(
        Path()..addPolygon([
          Offset(left, top + slant),
          Offset(right, top),
          Offset(right, top + 3.2),
          Offset(left, top + slant + 3.2),
        ], true),
        Paint()..color = theme.onLime,
      );
    paintText(
      canvas,
      formatCount(week.reps),
      AppType.note(theme.ink, weight: FontWeight.w600),
      Offset(x, top - 9),
    );
  }

  void paintWeekLabels(Canvas canvas) {
    final last = weeks.length - 1;
    // Every second week, counting back from this one. The marked week shows
    // too, in place of a neighbour it would run into.
    final isOffBeat = (last - marked).isOdd;
    for (final (index, week) in weeks.indexed) {
      final isMarked = index == marked;
      if (!isMarked) {
        if ((last - index).isOdd) continue;
        if (isOffBeat && (index - marked).abs() == 1) continue;
      }
      paintText(
        canvas,
        formatDate(week.start),
        AppType.axis(
          isMarked ? theme.ink : theme.ink2,
        ).copyWith(fontWeight: isMarked ? FontWeight.w600 : null),
        Offset(geometry.xOf(index), WeightChartGeometry.weekLabel),
      );
    }
  }

  void paintWeight(Canvas canvas) {
    final points = [
      for (final (index, week) in weeks.indexed)
        if (week.grams case final grams?)
          (
            index: index,
            grams: grams,
            at: Offset(geometry.xOf(index), geometry.yOf(grams)),
          ),
    ];
    if (points.isEmpty) return;

    final line = Paint()
      ..color = theme.blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 1; i < points.length; i++) {
      final from = points[i - 1];
      final to = points[i];
      if (to.index - from.index == 1) {
        canvas.drawLine(from.at, to.at, line);
      } else {
        // Nobody stood on a scale in between, so it does not claim to know.
        paintDots(canvas, from.at, to.at);
      }
    }

    for (final (i, point) in points.indexed) {
      if (i == points.length - 1) {
        canvas.drawCircle(point.at, 8, Paint()..color = theme.blue);
        continue;
      }
      canvas
        ..drawCircle(
          point.at,
          5.2,
          Paint()
            ..color = point.index == marked ? theme.blueSoft : theme.background,
        )
        ..drawCircle(point.at, 5.2, line..strokeWidth = 2.8);
    }

    final labelled = <int>{0, points.length - 1};
    if (points.length >= 5) labelled.add(middleOf(points.map((p) => p.index)));
    for (final (i, point) in points.indexed) {
      if (isPicked && point.index == marked) labelled.add(i);
    }
    for (final i in labelled) {
      final at = points[i].at;
      final before = i == 0 ? null : points[i - 1].at;
      final after = i == points.length - 1 ? null : points[i + 1].at;
      final isBelow =
          isClear(at, before, below: true) && isClear(at, after, below: true) ||
          !(isClear(at, before, below: false) &&
              isClear(at, after, below: false));
      paintText(
        canvas,
        gramsToDisplay(points[i].grams, unit).toStringAsFixed(1),
        AppType.note(theme.blue),
        at.translate(0, isBelow ? 21 : -19),
      );
    }
  }

  /// The point before the first gap, or failing that the one in the middle.
  int middleOf(Iterable<int> indexes) {
    final all = indexes.toList();
    for (var i = 2; i < all.length - 1; i++) {
      if (all[i + 1] - all[i] > 1) return i;
    }
    return all.length ~/ 2;
  }

  /// Whether a label on this side of [at] misses the line to [next].
  bool isClear(Offset at, Offset? next, {required bool below}) {
    if (next == null) return true;
    final across = (next.dx - at.dx).abs();
    if (across == 0) return true;
    final drop = (next.dy - at.dy) / across * 16;
    return below ? drop < 9 : drop > -9;
  }

  void paintDots(Canvas canvas, Offset from, Offset to) {
    final length = (to - from).distance;
    final step = (to - from) / length;
    final paint = Paint()..color = theme.blue;
    for (var along = 15.0; along <= length - 11; along += 8.6) {
      canvas.drawCircle(from + step * along, 1.6, paint);
    }
  }

  void paintText(Canvas canvas, String text, TextStyle style, Offset centre) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
    painter
      ..paint(
        canvas,
        centre - Offset(painter.width / 2, painter.height / 2),
      )
      ..dispose();
  }

  @override
  bool shouldRepaint(WeightChartPainter oldDelegate) =>
      oldDelegate.band != band ||
      oldDelegate.marked != marked ||
      oldDelegate.isPicked != isPicked ||
      oldDelegate.unit != unit ||
      oldDelegate.theme != theme ||
      oldDelegate.textScaler != textScaler ||
      oldDelegate.geometry.pitch != geometry.pitch ||
      oldDelegate.geometry.weeks != geometry.weeks;
}
