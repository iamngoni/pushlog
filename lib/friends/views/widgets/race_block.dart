//
//  pushlog
//  race_block.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/press_feedback.dart';
import 'package:pushlog/friends/models/race.dart';
import 'package:pushlog/friends/models/race_standing.dart';
import 'package:pushlog/friends/views/widgets/race_row.dart';
import 'package:pushlog/friends/views/widgets/race_words.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// You and your nearest rival, one lane each. Opens Friends.
class RaceBlock extends StatelessWidget {
  const RaceBlock({
    required this.race,
    required this.myMarks,
    required this.onOpen,
    this.isPreview = false,
    super.key,
  });

  final Race race;

  /// Your reps today, with any being added by hand on the end.
  final List<RepMark> myMarks;

  /// True while those extra reps have not been saved.
  final bool isPreview;

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final rival = race.rival;
    final headline = isPreview ? race.headlineIf(l10n) : race.headline(l10n);

    if (rival == null) {
      return PressFeedback(
        onTap: onOpen,
        scale: 0.99,
        semanticLabel: '${l10n.raceAlone}. ${l10n.raceAloneDetail}',
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(headline, style: AppType.action(theme.ink)),
                    Text(
                      l10n.raceAloneDetail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.detail(theme.ink2),
                    ),
                  ],
                ),
              ),
              Icon(AppIcons.right, size: 14, color: theme.ink2),
            ],
          ),
        ),
      );
    }

    final isAhead = race.standing == RaceStanding.ahead;
    final most = race.mine > race.theirs ? race.mine : race.theirs;
    final rows = [
      RaceRow.friend(
        friend: rival,
        reps: race.theirs,
        toGo: isAhead ? most - race.theirs : 0,
      ),
      RaceRow.mine(
        me: race.me,
        marks: myMarks,
        reps: race.mine,
        toGo: most - race.mine,
      ),
    ];

    return PressFeedback(
      onTap: onOpen,
      scale: 0.99,
      semanticLabel: [
        headline,
        race.place(l10n),
        l10n.raceSpoken(rival.label, race.theirs),
        l10n.raceSpoken(l10n.raceMe, race.mine),
        l10n.raceOpen,
      ].join('. '),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  headline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.action(theme.ink),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                race.standing == RaceStanding.notStarted
                    ? l10n.raceNobodyYetDetail
                    : race.place(l10n),
                style: AppType.meta(theme.ink2),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Whoever is in front goes on top, as on a scoreboard.
          ...(isAhead ? rows.reversed : rows).expand(
            (row) => [row, const SizedBox(height: 9)],
          ),
        ],
      ),
    );
  }
}
