//
//  pushlog
//  status_icons_painter.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';

/// Signal, wifi and a full battery.
class StatusIconsPainter extends CustomPainter {
  const StatusIconsPainter(this.color);

  final Color color;

  static const Size size = Size(68, 13);

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = color;
    for (var bar = 0; bar < 4; bar++) {
      final height = 4.5 + bar * 2.4;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(bar * 4.7, 12 - height, 3.2, height),
          const Radius.circular(0.9),
        ),
        fill,
      );
    }

    const middle = Offset(31, 12);
    for (final (radius, width) in const [(9.9, 2.4), (6.1, 2.4), (2.0, 4.0)]) {
      canvas.drawArc(
        Rect.fromCircle(center: middle, radius: radius),
        -2.36,
        1.58,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width,
      );
    }

    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(43.5, 0.5, 22, 11.5),
          const Radius.circular(3.6),
        ),
        Paint()
          ..color = color.withValues(alpha: 0.4)
          ..style = PaintingStyle.stroke,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(45.2, 2.2, 18.6, 8.1),
          const Radius.circular(2.2),
        ),
        fill,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(66.8, 4.3, 1.4, 4),
          const Radius.circular(0.7),
        ),
        Paint()..color = color.withValues(alpha: 0.5),
      );
  }

  @override
  bool shouldRepaint(StatusIconsPainter oldDelegate) =>
      oldDelegate.color != color;
}
