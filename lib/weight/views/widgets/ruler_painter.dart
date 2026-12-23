//
//  pushlog
//  ruler_painter.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';

/// One whole kilogram or pound of ruler, starting on its long tick.
class RulerPainter extends CustomPainter {
  const RulerPainter({
    required this.whole,
    required this.marked,
    required this.tick,
    required this.theme,
  });

  final int whole;

  /// Tenths of the last weigh-in.
  final int? marked;

  final double tick;
  final AppTheme theme;

  static const double top = 14;

  @override
  void paint(Canvas canvas, Size size) {
    final small = Paint()..color = theme.slotMark;
    for (var tenth = 0; tenth < 10; tenth++) {
      final (height, width, paint) = switch (tenth) {
        0 => (50.0, 3.0, Paint()..color = theme.ink),
        5 => (34.0, 2.5, small),
        _ => (20.0, 2.0, small),
      };
      canvas.drawRect(
        Rect.fromLTWH(tenth * tick - width / 2, top, width, height),
        paint,
      );
    }

    final label = TextPainter(
      text: TextSpan(
        text: '$whole',
        style: AppType.number(25, color: theme.ink2, height: 1),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label
      ..paint(canvas, Offset(-label.width / 2, top + 64.5 - label.height / 2))
      ..dispose();

    final last = marked;
    if (last == null || last ~/ 10 != whole) return;
    final x = (last % 10) * tick;
    canvas.drawPath(
      Path()..addPolygon([
        Offset(x - 6, 2),
        Offset(x + 6, 2),
        Offset(x, 11),
      ], true),
      small,
    );
  }

  @override
  bool shouldRepaint(RulerPainter oldDelegate) =>
      oldDelegate.whole != whole ||
      oldDelegate.marked != marked ||
      oldDelegate.theme != theme;
}
