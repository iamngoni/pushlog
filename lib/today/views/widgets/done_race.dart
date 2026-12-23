//
//  pushlog
//  done_race.dart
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
import 'package:pushlog/core/views/widgets/button_size.dart';
import 'package:pushlog/core/views/widgets/portrait.dart';
import 'package:pushlog/core/views/widgets/press_feedback.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/friends/models/race.dart';
import 'package:pushlog/friends/views/widgets/race_words.dart';
import 'package:pushlog/l10n/l10n.dart';

/// The last line of a finished day: who is still ahead, and a way to do
/// something about it.
class DoneRace extends StatelessWidget {
  const DoneRace({
    required this.race,
    required this.onOpen,
    required this.onExtra,
    super.key,
  });

  /// Null until friends have loaded.
  final Race? race;

  final VoidCallback onOpen;
  final VoidCallback onExtra;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final standing = race;
    final rival = standing?.rival;
    return Row(
      children: [
        Expanded(
          child: standing == null
              ? const SizedBox.shrink()
              : PressFeedback(
                  onTap: onOpen,
                  semanticLabel: '${standing.summary(l10n)}. ${l10n.raceOpen}',
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppLayout.minTapTarget,
                    ),
                    child: Row(
                      children: [
                        if (rival != null) ...[
                          Portrait(
                            initials: rival.initials,
                            photoUrl: rival.photoUrl,
                            size: 34,
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: Text(
                            standing.summary(l10n),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.row(
                              theme.ink,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
        const SizedBox(width: 12),
        PushlogButton(
          label: l10n.extraReps,
          icon: AppIcons.plus,
          size: ButtonSize.small,
          expand: false,
          onPressed: onExtra,
        ),
      ],
    );
  }
}
