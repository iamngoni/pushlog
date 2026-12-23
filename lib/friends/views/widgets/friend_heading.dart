//
//  pushlog
//  friend_heading.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/portrait.dart';
import 'package:pushlog/friends/models/friend_profile.dart';
import 'package:pushlog/l10n/l10n.dart';

/// Who they are and how they are doing.
class FriendHeading extends StatelessWidget {
  const FriendHeading({required this.friend, super.key});

  final FriendProfile friend;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    return Row(
      children: [
        Portrait(
          initials: friend.initials,
          photoUrl: friend.photoUrl,
          size: 92,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    friend.label,
                    maxLines: 1,
                    style: AppType.number(42, color: theme.ink),
                  ),
                ),
              ),
              Text(
                friend.bestDay == 0
                    ? l10n.friendRun(friend.streak)
                    : l10n.friendRunBest(
                        l10n.friendRun(friend.streak),
                        formatCount(friend.bestDay),
                      ),
                style: AppType.body(theme.ink),
              ),
              Text(
                l10n.friendAllTime(formatCount(friend.totalAllTime)),
                style: AppType.body(theme.ink2),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
