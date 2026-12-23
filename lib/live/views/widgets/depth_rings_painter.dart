//
//  pushlog
//  depth_rings_painter.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The ring a face has to fill for a rep to count, and the ripples once it
/// has.
class DepthRingsPainter extends CustomPainter {
  const DepthRingsPainter({
    required this.centre,
    required this.radii,
    required this.color,
    required this.thickness,
    required this.isDashed,
  });

  final Offset centre;
  final List<double> radii;
  final Color color;
  final double thickness;
  final bool isDashed;

  @override
  void paint(Canvas canvas, Size size) {
    final brush = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = thickness
      ..color = color;
    for (final radius in radii) {
      if (!isDashed) {
        canvas.drawCircle(centre, radius, brush);
        continue;
      }
      final circle = Rect.fromCircle(center: centre, radius: radius);
      final dashes = math.max(12, (radius * 2 * math.pi / 12).round());
      final step = 2 * math.pi / dashes;
      final path = Path();
      for (var dash = 0; dash < dashes; dash++) {
        path.addArc(circle, dash * step, step * 0.38);
      }
      canvas.drawPath(path, brush);
    }
  }

  @override
  bool shouldRepaint(DepthRingsPainter oldDelegate) =>
      oldDelegate.centre != centre ||
      oldDelegate.color != color ||
      oldDelegate.thickness != thickness ||
      oldDelegate.isDashed != isDashed ||
      oldDelegate.radii.length != radii.length ||
      oldDelegate.radii.first != radii.first;
}
