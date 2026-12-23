//
//  pushlog
//  trend_painter.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';

/// A straight line from where someone was to where they are.
///
/// Straight because only the two ends are known. What happened in between
/// is not shared, so nothing is drawn that would suggest otherwise.
class TrendPainter extends CustomPainter {
  const TrendPainter({required this.slope, required this.color});

  /// 1 climbs the full height, -1 falls it.
  final double slope;
  final Color color;

  static const double dot = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.height / 2;
    final reach = (middle - dot) * slope.clamp(-1, 1);
    final end = Offset(size.width - dot, middle - reach);
    canvas
      ..drawLine(
        Offset(1.5, middle + reach),
        end,
        Paint()
          ..color = color
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(end, dot, Paint()..color = color);
  }

  @override
  bool shouldRepaint(TrendPainter oldDelegate) =>
      oldDelegate.slope != slope || oldDelegate.color != color;
}
