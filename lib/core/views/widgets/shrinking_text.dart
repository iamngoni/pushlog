//
//  pushlog
//  shrinking_text.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';

/// Words kept on one line, drawn smaller when there is no room for them.
///
/// For titles and names. A small one still says who or where, and half of
/// one does not.
class ShrinkingText extends StatelessWidget {
  const ShrinkingText(
    this.text, {
    required this.style,
    this.alignment = Alignment.centerLeft,
    super.key,
  });

  final String text;
  final TextStyle style;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: Text(text, maxLines: 1, style: style),
    );
  }
}
