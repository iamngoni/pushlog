//
//  pushlog
//  claim_field.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/inline_problem.dart';
import 'package:pushlog/l10n/l10n.dart';

/// Where someone types the username they want. Only takes what a username
/// can be made of, and says what is still missing.
class ClaimField extends StatelessWidget {
  const ClaimField({
    required this.controller,
    required this.isEnabled,
    required this.onSubmitted,
    this.problem,
    super.key,
  });

  final TextEditingController controller;
  final bool isEnabled;
  final VoidCallback onSubmitted;

  /// Why the last one was turned down.
  final String? problem;

  static const int shortest = 3;
  static const int longest = 20;

  static bool isLongEnough(String name) => name.length >= shortest;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final hint = AppType.number(42, color: theme.slotMark, height: 1.2);
    final wrong = problem;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          decoration: BoxDecoration(
            color: theme.slot,
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          child: Row(
            children: [
              ExcludeSemantics(child: Text('@', style: hint)),
              Expanded(
                child: TextField(
                  controller: controller,
                  autofocus: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  enabled: isEnabled,
                  textInputAction: TextInputAction.done,
                  cursorColor: theme.ink,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9_]')),
                    LengthLimitingTextInputFormatter(longest),
                  ],
                  style: AppType.number(42, color: theme.ink, height: 1.2),
                  decoration: InputDecoration.collapsed(
                    hintText: l10n.usernameHint,
                    hintStyle: hint,
                  ),
                  onSubmitted: (_) => onSubmitted(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) => Text(
            value.text.isNotEmpty && !isLongEnough(value.text)
                ? l10n.usernameTooShort
                : l10n.usernameRule,
            style: AppType.note(theme.ink2),
          ),
        ),
        if (wrong != null && wrong.isNotEmpty) ...[
          const SizedBox(height: 14),
          InlineProblem(wrong),
        ],
      ],
    );
  }
}
