//
//  pushlog
//  cut_words.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// What nobody could read in full: sentences that stop half way through,
/// and words broken in the middle to fit.
///
/// Flutter reports neither. It only complains about things that stick out.
Iterable<String> cutWords(WidgetTester tester) sync* {
  final paragraphs = tester.allRenderObjects.whereType<RenderParagraph>();
  for (final paragraph in paragraphs) {
    if (paragraph.debugNeedsLayout) continue;
    final sentence = paragraph.text.toPlainText();
    if (paragraph.didExceedMaxLines) {
      yield '"$sentence" is cut short';
      continue;
    }
    // A line may end after a hyphen, so "push-ups" counts as two words.
    for (final word in RegExp(r'[^\s\-–—/]{2,}').allMatches(sentence)) {
      final lines = paragraph
          .getBoxesForSelection(
            TextSelection(baseOffset: word.start, extentOffset: word.end),
          )
          .map((box) => box.top.round())
          .toSet();
      if (lines.length > 1) {
        yield '"${word[0]}" is broken in "$sentence"';
      }
    }
  }
}
