//
//  pushlog
//  friends_alone.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:pushlog/auth/models/user_profile.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/services/external_links.dart';
import 'package:pushlog/core/utils/share_text.dart';
import 'package:pushlog/core/views/widgets/button_size.dart';
import 'package:pushlog/core/views/widgets/press_feedback.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/friends/models/friend_profile.dart';
import 'package:pushlog/friends/views/widgets/board_lane.dart';
import 'package:pushlog/friends/views/widgets/friends_header.dart';
import 'package:pushlog/friends/views/widgets/open_lane.dart';
import 'package:pushlog/friends/views/widgets/username_box.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// The board before anyone else is on it: your lane, and room for three
/// more.
class FriendsAlone extends StatelessWidget {
  const FriendsAlone({
    required this.me,
    required this.marks,
    required this.reps,
    required this.requests,
    required this.onAdd,
    required this.onSearch,
    super.key,
  });

  final UserProfile me;
  final List<RepMark> marks;
  final int reps;
  final int requests;
  final VoidCallback onAdd;

  /// The same page, with the keyboard already up.
  final VoidCallback onSearch;

  static const double laneHeight = 70;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final handle = '@${me.publicLabel}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FriendsHeader(requests: requests, onAdd: onAdd),
            const SizedBox(height: 14),
            Text(
              l10n.friendsAloneTitle,
              style: AppType.number(31, color: theme.ink),
            ),
            const SizedBox(height: 4),
            Text(l10n.friendsAloneHelp, style: AppType.body(theme.ink2)),
            const SizedBox(height: 14),
            BoardLane(
              runner: FriendProfile.fromUserProfile(
                me,
                isMe: true,
                todayCount: reps,
              ),
              marks: marks,
              reps: reps,
              toGo: 0,
              pitch: BoardLane.widestPitch,
              height: laneHeight,
            ),
            for (var lane = 0; lane < 3; lane++) ...[
              const SizedBox(height: 8),
              OpenLane(height: laneHeight, onTap: onSearch),
            ],
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.findByUsername, style: AppType.section(theme.ink)),
              const SizedBox(height: 7),
              PressFeedback(
                onTap: onSearch,
                scale: 0.99,
                semanticLabel: l10n.findByUsername,
                child: UsernameBox(
                  child: Text(
                    '@${l10n.usernameHint}',
                    style: AppType.section(
                      theme.ink2,
                    ).copyWith(fontWeight: FontWeight.w500),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.sendYours, style: AppType.meta(theme.ink2)),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            handle,
                            maxLines: 1,
                            style: AppType.number(33, color: theme.ink),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Builder(
                    builder: (context) => PushlogButton(
                      label: l10n.shareAction,
                      icon: AppIcons.share,
                      size: ButtonSize.medium,
                      expand: false,
                      onPressed: () => unawaited(
                        shareText(
                          context,
                          l10n.shareText(
                            me.publicLabel,
                            '${PushlogLinks.website}',
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
