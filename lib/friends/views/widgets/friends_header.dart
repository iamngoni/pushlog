//
//  pushlog
//  friends_header.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/button_size.dart';
import 'package:pushlog/core/views/widgets/button_tone.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/core/views/widgets/shrinking_text.dart';
import 'package:pushlog/l10n/l10n.dart';

/// The tab's name, and the way to add someone.
class FriendsHeader extends StatelessWidget {
  const FriendsHeader({required this.requests, required this.onAdd, super.key});

  /// People waiting for an answer.
  final int requests;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: ShrinkingText(
              l10n.friendsTitle,
              style: AppType.number(40, color: theme.ink),
            ),
          ),
        ),
        const SizedBox(width: 12),
        PushlogButton(
          label: requests == 0 ? l10n.addFriend : l10n.friendRequests(requests),
          icon: AppIcons.addFriend,
          size: ButtonSize.small,
          tone: ButtonTone.quiet,
          expand: false,
          onPressed: onAdd,
        ),
      ],
    );
  }
}
