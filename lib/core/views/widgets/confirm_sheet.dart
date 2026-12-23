//
//  pushlog
//  confirm_sheet.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/material.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/button_tone.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/core/views/widgets/pushlog_sheet.dart';
import 'package:pushlog/l10n/l10n.dart';

/// Asks before doing something that cannot be tapped away again.
///
/// Says what will be lost, and names the action on the button rather than
/// offering a "Yes". Closing the sheet any other way counts as no.
class ConfirmSheet extends StatelessWidget {
  const ConfirmSheet({
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel,
    this.losesSomething = true,
    super.key,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String? cancelLabel;

  /// Red is kept for what cannot be brought back. Signing out can.
  final bool losesSomething;

  static Future<bool> ask(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    String? cancelLabel,
    bool losesSomething = true,
  }) async {
    final confirmed = await PushlogSheet.show<bool>(
      context,
      builder: (_) => ConfirmSheet(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        losesSomething: losesSomething,
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppLayout.side,
        8,
        AppLayout.side,
        12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppType.number(34, color: theme.ink)),
          const SizedBox(height: 10),
          Text(message, style: AppType.body(theme.ink2)),
          const SizedBox(height: 24),
          PushlogButton(
            label: confirmLabel,
            tone: losesSomething ? ButtonTone.removeForGood : ButtonTone.main,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 10),
          PushlogButton(
            label: cancelLabel ?? context.l10n.cancel,
            tone: ButtonTone.quiet,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }
}
