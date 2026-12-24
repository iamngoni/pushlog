//
//  pushlog
//  pushlog_logo_painter.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/24.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';

/// Paints the Pushlog mark from the corners in `Pushlog-logo-svg.svg`.
class PushlogLogoPainter extends CustomPainter {
  const PushlogLogoPainter(this.color);

  final Color color;

  /// The box the corners are measured in.
  static const Size box = Size(614, 567);

  static const List<Offset> tick = [
    Offset(612.8, 0),
    Offset(613.6, 2),
    Offset(613.5, 143.5),
    Offset(286.5, 567),
    Offset(219.7, 567),
    Offset(0, 284.7),
    Offset(117, 284.4),
    Offset(250.7, 454.7),
    Offset(510.6, 98.7),
    Offset(399.1, 98.9),
  ];

  static const List<Offset> shorterRep = [
    Offset(267.4, 225.5),
    Offset(267.9, 377.3),
    Offset(251, 398.1),
    Offset(167.7, 292.2),
  ];

  static const List<Offset> tallerRep = [
    Offset(398.6, 140),
    Offset(399.4, 210),
    Offset(300.7, 333.9),
    Offset(300.3, 202),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final mark = Path()
      ..addPolygon(tick, true)
      ..addPolygon(shorterRep, true)
      ..addPolygon(tallerRep, true);
    canvas
      ..save()
      ..scale(size.width / box.width, size.height / box.height)
      ..drawPath(mark, Paint()..color = color)
      ..restore();
  }

  @override
  bool shouldRepaint(PushlogLogoPainter oldDelegate) =>
      oldDelegate.color != color;
}
