//
//  pushlog
//  you_heading.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:pushlog/app/app_routes.dart';
import 'package:pushlog/auth/models/user_profile.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/button_size.dart';
import 'package:pushlog/core/views/widgets/button_tone.dart';
import 'package:pushlog/core/views/widgets/portrait.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/settings/views/widgets/username_sheet.dart';

/// Whose page this is, and the name friends know them by.
class YouHeading extends StatelessWidget {
  const YouHeading({required this.profile, super.key});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final handle = '@${profile.publicLabel}';
    final given = profile.displayName?.trim() ?? '';
    // Someone who hid their name when they signed in has only a username.
    final hasName = given.isNotEmpty && given != profile.username;
    return Row(
      children: [
        Portrait(
          initials: profile.initials,
          photoUrl: profile.photoUrl,
          size: 72,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  hasName ? given : handle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.number(
                    hasName ? 40 : 32,
                    color: theme.ink,
                    height: 1.05,
                  ),
                ),
              ),
              if (hasName)
                Text(
                  handle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.meta(theme.ink2),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        PushlogButton(
          label: l10n.edit,
          tone: ButtonTone.quiet,
          size: ButtonSize.small,
          expand: false,
          onPressed: () => unawaited(
            AppRoutes.sheet<void>(
              context,
              (_) => UsernameSheet(current: profile.username ?? ''),
            ),
          ),
        ),
      ],
    );
  }
}
