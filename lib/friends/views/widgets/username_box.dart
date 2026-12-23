//
//  pushlog
//  username_box.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';

/// The box a username is typed in.
class UsernameBox extends StatelessWidget {
  const UsernameBox({required this.child, this.trailing, super.key});

  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.only(left: 18, right: 6),
      decoration: BoxDecoration(
        color: theme.slot,
        borderRadius: BorderRadius.circular(AppRadius.button),
      ),
      child: Row(
        children: [
          Icon(AppIcons.search, size: 20, color: theme.ink),
          const SizedBox(width: 11),
          Expanded(child: child),
          ?trailing,
        ],
      ),
    );
  }
}
