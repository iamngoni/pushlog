//
//  pushlog
//  big_number.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/cap_height_box.dart';

/// A number big enough to be the picture on the page.
///
/// It keeps its size whatever text size the phone is set to. It is already
/// larger than anything that setting asks for, and growing it further would
/// only push the buttons off the screen.
class BigNumber extends StatelessWidget {
  const BigNumber(
    this.text, {
    required this.size,
    required this.color,
    this.spacing = 0,
    this.aligned = false,
    this.semanticsLabel,
    super.key,
  });

  final String text;
  final double size;
  final Color color;
  final double spacing;

  /// Gives every digit the same width, for a number that ticks in place.
  final bool aligned;

  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return CapHeightBox(
      fontSize: size,
      child: Text(
        text,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.visible,
        semanticsLabel: semanticsLabel,
        textScaler: TextScaler.noScaling,
        style: AppType.number(
          size,
          color: color,
          spacing: spacing,
          aligned: aligned,
          height: 1,
        ),
      ),
    );
  }
}
