//
//  pushlog
//  friend_request_block.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/button_size.dart';
import 'package:pushlog/core/views/widgets/button_tone.dart';
import 'package:pushlog/core/views/widgets/portrait.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/friends/models/friend_request.dart';
import 'package:pushlog/l10n/l10n.dart';

/// Someone asking to see your reps, and to show you theirs.
class FriendRequestBlock extends StatelessWidget {
  const FriendRequestBlock({
    required this.request,
    required this.isBusy,
    required this.onAccept,
    required this.onDecline,
    super.key,
  });

  final FriendRequest request;
  final bool isBusy;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  String? askedOn(AppLocalizations l10n) {
    final asked = request.createdAt?.toLocal();
    if (asked == null) return null;
    return switch (daysBetween(asked, DateTime.now())) {
      <= 0 => l10n.friendAskedToday,
      1 => l10n.friendAskedYesterday,
      _ => l10n.friendAskedOn(formatShortDay(asked)),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final asked = askedOn(l10n);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Portrait(
                initials: request.label.isEmpty
                    ? ''
                    : request.label.substring(0, 1),
                photoUrl: request.photoUrl,
                size: 72,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.friendWantsToJoin(request.label),
                      style: AppType.number(30, color: theme.ink),
                    ),
                    if (asked != null)
                      Text(asked, style: AppType.meta(theme.ink2)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                flex: 120,
                child: PushlogButton(
                  label: l10n.decline,
                  tone: ButtonTone.quiet,
                  size: ButtonSize.medium,
                  onPressed: isBusy ? null : onDecline,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 232,
                child: PushlogButton(
                  label: l10n.acceptAndShare,
                  size: ButtonSize.medium,
                  isBusy: isBusy,
                  onPressed: onAccept,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
