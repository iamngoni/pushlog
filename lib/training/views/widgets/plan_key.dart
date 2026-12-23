//
//  pushlog
//  plan_key.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/training/views/widgets/session_squares.dart';

/// What the squares and flags beside each week stand for.
class PlanKey extends StatelessWidget {
  const PlanKey({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final style = AppType.note(theme.ink2);
    return Wrap(
      spacing: 24,
      runSpacing: 4,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SessionSquares([true]),
            const SizedBox(width: 8),
            Flexible(child: Text(l10n.planKeyDone, style: style)),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.flag, size: 14, color: theme.ink),
            const SizedBox(width: 8),
            Flexible(child: Text(l10n.planKeyTest, style: style)),
          ],
        ),
      ],
    );
  }
}
