//
//  pushlog
//  callout_layout.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/rendering.dart';

/// Centres a bubble over [x], or as near as it can without leaving the
/// lane.
class CalloutLayout extends SingleChildLayoutDelegate {
  const CalloutLayout({required this.x});

  final double x;

  /// How far a bubble may reach into the lane's own margin.
  static const double overhang = 8;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(
        Size(constraints.maxWidth + overhang * 2, constraints.maxHeight),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final furthest = size.width + overhang - childSize.width;
    final left = x - childSize.width / 2;
    if (furthest <= -overhang) return const Offset(-overhang, 0);
    return Offset(left.clamp(-overhang, furthest), 0);
  }

  @override
  bool shouldRelayout(CalloutLayout oldDelegate) => oldDelegate.x != x;
}
