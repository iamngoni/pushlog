//
//  pushlog
//  load_failed_page.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/bottom_actions.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/core/views/widgets/pushlog_page.dart';
import 'package:pushlog/l10n/l10n.dart';

/// Only reached on a phone that has never loaded this account before. Any
/// other phone starts from its own copy, signal or not.
class LoadFailedPage extends StatelessWidget {
  const LoadFailedPage({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    return PushlogPage(
      bottom: BottomActions(
        child: PushlogButton(
          label: l10n.tryAgain,
          icon: AppIcons.again,
          onPressed: onRetry,
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppLayout.side),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(AppIcons.notBackedUp, size: 40, color: theme.ink),
              const SizedBox(height: 16),
              Text(
                l10n.loadFailedTitle,
                style: AppType.number(42, color: theme.ink),
              ),
              const SizedBox(height: 10),
              Text(l10n.loadFailedHelp, style: AppType.body(theme.ink2)),
            ],
          ),
        ),
      ),
    );
  }
}
