//
//  pushlog
//  effort_painter.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';

/// Ten bars under one slope, filled up to the one chosen.
class EffortPainter extends CustomPainter {
  const EffortPainter({
    required this.effort,
    required this.color,
    required this.emptyColor,
  });

  final int effort;
  final Color color;
  final Color emptyColor;

  @override
  void paint(Canvas canvas, Size size) {
    const count = 10;
    final pitch = size.width / (count - 0.187);
    final width = pitch * 0.813;
    final shortest = size.height * 0.38;
    final rise = (size.height - shortest) / (count - 1);
    final slant = rise * 2;
    for (var bar = 0; bar < count; bar++) {
      final left = bar * pitch;
      final top = size.height - shortest - rise * bar;
      canvas.drawPath(
        Path()..addPolygon([
          Offset(left, size.height),
          Offset(left, top + slant),
          Offset(left + width, top),
          Offset(left + width, size.height),
        ], true),
        Paint()..color = bar < effort ? color : emptyColor,
      );
    }
  }

  @override
  bool shouldRepaint(EffortPainter oldDelegate) =>
      oldDelegate.effort != effort ||
      oldDelegate.color != color ||
      oldDelegate.emptyColor != emptyColor;
}
