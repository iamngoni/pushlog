//
//  pushlog
//  fill_clipper.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';

/// Keeps the left [width] of whatever it cuts.
class FillClipper extends CustomClipper<Rect> {
  const FillClipper(this.width);

  final double width;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, width.clamp(0, size.width), size.height);

  @override
  bool shouldReclip(FillClipper oldClipper) => oldClipper.width != width;
}
