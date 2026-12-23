//
//  pushlog
//  circle_clipper.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';

/// A circle of a given width in the middle of whatever it cuts.
class CircleClipper extends CustomClipper<Rect> {
  const CircleClipper(this.diameter);

  final double diameter;

  @override
  Rect getClip(Size size) =>
      Rect.fromCircle(center: size.center(Offset.zero), radius: diameter / 2);

  @override
  bool shouldReclip(CircleClipper oldClipper) =>
      oldClipper.diameter != diameter;
}
