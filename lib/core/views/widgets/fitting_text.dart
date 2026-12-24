//
//  pushlog
//  fitting_text.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/utils/text_width.dart';

/// The first of several ways of saying something that fits on one line.
///
/// Shorter words beat a second line. When even the shortest are too long
/// they take one, because a sentence that stops half way through is worse.
/// A screen reader always gets the first.
class FittingText extends StatelessWidget {
  const FittingText(this.options, {required this.style, super.key})
    : assert(options.length > 0, 'There has to be something to say');

  /// Longest first.
  final List<String> options;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, room) => Text(
        options.firstWhere(
          (words) => textWidth(context, words, style) <= room.maxWidth,
          orElse: () => options.last,
        ),
        semanticsLabel: options.first,
        style: style,
      ),
    );
  }
}
