//
//  pushlog
//  text_link.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/press_feedback.dart';

/// Underlined words that open something. For what should be findable, and
/// is not what the page is for.
class TextLink extends StatelessWidget {
  const TextLink(this.label, {required this.onTap, super.key});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    return PressFeedback(
      onTap: onTap,
      semanticLabel: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppLayout.minTapTarget,
          minWidth: AppLayout.minTapTarget,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            label,
            style: AppType.note(theme.ink2).copyWith(
              decoration: TextDecoration.underline,
              decorationColor: theme.slotMark,
            ),
          ),
        ),
      ),
    );
  }
}
