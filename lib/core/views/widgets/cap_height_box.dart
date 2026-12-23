//
//  pushlog
//  cap_height_box.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/render_cap_height_box.dart';

/// Sizes a line of text to its digits rather than to its font.
///
/// A font leaves room above and below for accents and descenders. At 179
/// points that is over 50 points of air nobody asked for, and it moves with
/// the platform. This box is exactly as tall as the digits, so a number can
/// be set against the edge of another thing and actually touch it.
class CapHeightBox extends SingleChildRenderObjectWidget {
  const CapHeightBox({
    required this.fontSize,
    required super.child,
    super.key,
  });

  final double fontSize;

  @override
  RenderCapHeightBox createRenderObject(BuildContext context) =>
      RenderCapHeightBox(fontSize * AppType.digitHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderCapHeightBox renderObject,
  ) {
    renderObject.capHeight = fontSize * AppType.digitHeight;
  }
}
