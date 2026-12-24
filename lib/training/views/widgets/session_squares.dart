//
//  pushlog
//  session_squares.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';

/// One square for each session in a week, filled once it is done.
class SessionSquares extends StatelessWidget {
  const SessionSquares(this.sessions, {super.key});

  final List<bool> sessions;

  static const double size = 9;
  static const double pitch = 12;

  static double widthOf(int count) =>
      count == 0 ? 0 : (count - 1) * pitch + size;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: pitch - size,
        children: [
          for (final isDone in sessions)
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: isDone ? theme.ink : theme.slot,
                borderRadius: BorderRadius.circular(2.5),
                border: isDone
                    ? null
                    : Border.all(color: theme.slotMark, width: 1.5),
              ),
            ),
        ],
      ),
    );
  }
}
