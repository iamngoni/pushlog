//
//  pushlog
//  loading_marks_painter.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Seven marks, each a little behind the one before it.
class LoadingMarksPainter extends CustomPainter {
  LoadingMarksPainter({required this.wave, required this.color})
    : super(repaint: wave);

  static const int count = 7;

  final Animation<double> wave;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pitch = size.width / (count - 0.55);
    final mark = pitch * 0.45;
    final path = Path();
    for (var index = 0; index < count; index++) {
      final phase = wave.value - index / count * 0.7;
      final lift = (1 - math.cos(phase * 2 * math.pi)) / 2;
      final height = size.height * (0.14 + 0.86 * lift);
      final slant = math.min(mark * 0.62, height * 0.6);
      final left = index * pitch;
      path.addPolygon([
        Offset(left, size.height),
        Offset(left, size.height - height + slant),
        Offset(left + mark, size.height - height),
        Offset(left + mark, size.height),
      ], true);
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(LoadingMarksPainter oldDelegate) =>
      oldDelegate.color != color;
}
