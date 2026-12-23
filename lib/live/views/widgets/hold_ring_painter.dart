//
//  pushlog
//  hold_ring_painter.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// White, because it is drawn over whatever room the person is in.
class HoldRingPainter extends CustomPainter {
  const HoldRingPainter({required this.progress});

  final double progress;

  static const double thickness = 7;

  @override
  void paint(Canvas canvas, Size size) {
    final circle = (Offset.zero & size).deflate(thickness / 2);
    final brush = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness;
    canvas
      ..drawOval(circle, brush..color = const Color(0x80FFFFFF))
      ..drawArc(
        circle,
        -math.pi / 2,
        progress * 2 * math.pi,
        false,
        brush..color = const Color(0xFFFFFFFF),
      );
  }

  @override
  bool shouldRepaint(HoldRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
