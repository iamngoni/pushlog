//
//  pushlog
//  action_row.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/press_feedback.dart';

/// Something else you could do from here, and what it would involve.
class ActionRow extends StatelessWidget {
  const ActionRow({
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
    this.hasRule = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback onTap;

  /// Draws a line under the row.
  final bool hasRule;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    return PressFeedback(
      onTap: onTap,
      scale: 0.99,
      semanticLabel: '$title. $detail',
      child: Container(
        constraints: const BoxConstraints(minHeight: 66),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: hasRule
              ? Border(bottom: BorderSide(color: theme.line))
              : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 24, color: theme.ink),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppType.row(theme.ink, weight: FontWeight.w600),
                  ),
                  Text(detail, style: AppType.detail(theme.ink2)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(AppIcons.right, size: 14, color: theme.ink3),
          ],
        ),
      ),
    );
  }
}
