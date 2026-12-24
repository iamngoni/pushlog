//
//  pushlog
//  rep_field_painter.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/views/widgets/rep_marks_painter.dart';
import 'package:pushlog/settings/models/rep_field_layout.dart';
import 'package:pushlog/workout/models/data/rep_kind.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// Draws a mark for every rep, row after row, like lines of writing.
class RepFieldPainter extends CustomPainter {
  const RepFieldPainter({
    required this.reps,
    required this.layout,
    required this.color,
    required this.byHandColor,
  });

  final List<RepMark> reps;
  final RepFieldLayout layout;
  final Color color;
  final Color byHandColor;

  /// Share of a row given to a rep of unknown depth.
  static const double flatHeight = 0.62;

  @override
  void paint(Canvas canvas, Size size) {
    if (layout.perRow == 0) return;
    final counted = Path();
    final byHand = Path();
    for (var index = 0; index < reps.length; index++) {
      final rep = reps[index];
      final left = (index % layout.perRow) * layout.pitch;
      final right = left + layout.markWidth;
      final floor =
          (index ~/ layout.perRow) * layout.rowPitch + layout.rowHeight;
      final height = rep.isMeasured
          ? RepMarksPainter.heightOf(rep.depth!, layout.rowHeight)
          : layout.rowHeight * flatHeight;
      final slant = rep.isMeasured
          ? math.min(layout.markWidth * 0.62, height * 0.6)
          : 0.0;
      (rep.kind == RepKind.byHand ? byHand : counted).addPolygon([
        Offset(left, floor),
        Offset(left, floor - height + slant),
        Offset(right, floor - height),
        Offset(right, floor),
      ], true);
    }
    canvas
      ..drawPath(counted, Paint()..color = color)
      ..drawPath(byHand, Paint()..color = byHandColor);
  }

  @override
  bool shouldRepaint(RepFieldPainter oldDelegate) =>
      oldDelegate.reps != reps ||
      oldDelegate.layout.pitch != layout.pitch ||
      oldDelegate.layout.perRow != layout.perRow ||
      oldDelegate.color != color ||
      oldDelegate.byHandColor != byHandColor;
}
