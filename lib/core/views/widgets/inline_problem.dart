//
//  pushlog
//  inline_problem.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';

/// Something that went wrong on this page, said where it happened.
class InlineProblem extends StatelessWidget {
  const InlineProblem(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The colour is not the only sign that something is wrong.
          Icon(AppIcons.problem, size: 18, color: theme.red),
          const SizedBox(width: 9),
          Expanded(child: Text(message, style: AppType.note(theme.red))),
        ],
      ),
    );
  }
}
