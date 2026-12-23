//
//  pushlog
//  render_cap_height_box.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/rendering.dart';

/// Lays its child out as tall as the digits in it. See `CapHeightBox`.
class RenderCapHeightBox extends RenderShiftedBox {
  RenderCapHeightBox(this._capHeight) : super(null);

  double _capHeight;

  double get capHeight => _capHeight;

  set capHeight(double value) {
    if (value == _capHeight) return;
    _capHeight = value;
    markNeedsLayout();
  }

  BoxConstraints _childConstraints(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: constraints.maxWidth);

  @override
  double computeMinIntrinsicHeight(double width) => _capHeight;

  @override
  double computeMaxIntrinsicHeight(double width) => _capHeight;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final size = child?.getDryLayout(_childConstraints(constraints));
    return constraints.constrain(Size(size?.width ?? 0, _capHeight));
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => _capHeight;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) => _capHeight;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.constrain(Size(0, _capHeight));
      return;
    }
    child.layout(_childConstraints(constraints), parentUsesSize: true);
    size = constraints.constrain(Size(child.size.width, _capHeight));
    final baseline =
        child.getDistanceToBaseline(TextBaseline.alphabetic) ??
        child.size.height;
    (child.parentData! as BoxParentData).offset = Offset(
      0,
      _capHeight - baseline,
    );
  }
}
