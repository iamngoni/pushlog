//
//  pushlog
//  username_field.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/press_feedback.dart';
import 'package:pushlog/friends/views/widgets/username_box.dart';
import 'package:pushlog/l10n/l10n.dart';

/// Where a friend's username is typed. The "@" is already there.
class UsernameField extends StatelessWidget {
  const UsernameField({
    required this.controller,
    required this.onChanged,
    this.isFocused = false,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool isFocused;

  void clear() {
    controller.clear();
    onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final hint = AppType.section(theme.ink2).copyWith(
      fontWeight: FontWeight.w500,
    );
    return UsernameBox(
      trailing: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) => value.text.isEmpty
            ? const SizedBox(width: 12)
            : PressFeedback(
                onTap: clear,
                semanticLabel: l10n.clearSearch,
                child: SizedBox.square(
                  dimension: AppLayout.minTapTarget,
                  child: Icon(AppIcons.clear, size: 21, color: theme.ink2),
                ),
              ),
      ),
      child: Row(
        children: [
          ExcludeSemantics(child: Text('@', style: hint)),
          Expanded(
            child: TextField(
              controller: controller,
              autofocus: isFocused,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.search,
              cursorColor: theme.ink,
              inputFormatters: [
                // People paste the "@" along with the name.
                FilteringTextInputFormatter.deny(RegExp(r'[@\s]')),
                LengthLimitingTextInputFormatter(40),
              ],
              style: AppType.section(theme.ink),
              decoration: InputDecoration(
                hintText: l10n.usernameHint,
                hintStyle: hint,
                border: InputBorder.none,
                isCollapsed: true,
                // As tall as the box, so that all of it can be tapped.
                contentPadding: const EdgeInsets.symmetric(vertical: 16.5),
              ),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
