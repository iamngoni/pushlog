//
//  pushlog
//  whole_words.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/utils/text_width.dart';

/// A sentence that never breaks in the middle of a word.
///
/// For the ones with a username in them. That can be twenty letters with
/// nowhere to break, so the whole sentence gets smaller until it fits.
class WholeWords extends StatelessWidget {
  const WholeWords(this.text, {required this.style, super.key});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, room) {
        final longest = [
          for (final word in text.split(' ')) textWidth(context, word, style),
        ].reduce(math.max);
        final size = style.fontSize;
        return Text(
          text,
          style: size == null || longest <= room.maxWidth
              ? style
              : style.copyWith(fontSize: size * room.maxWidth / longest * 0.99),
        );
      },
    );
  }
}
