//
//  pushlog
//  board_today.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/button_size.dart';
import 'package:pushlog/core/views/widgets/button_tone.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/core/views/widgets/whole_words.dart';
import 'package:pushlog/friends/models/friend_profile.dart';
import 'package:pushlog/friends/models/race.dart';
import 'package:pushlog/friends/views/widgets/board_lane.dart';
import 'package:pushlog/friends/views/widgets/board_words.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// Today, one lane each, most reps first.
class BoardToday extends StatefulWidget {
  const BoardToday({
    required this.race,
    required this.myMarks,
    required this.onOpen,
    super.key,
  });

  final Race race;
  final List<RepMark> myMarks;
  final ValueChanged<FriendProfile> onOpen;

  /// Lanes before the rest are folded away.
  static const int mostLanes = 7;

  @override
  State<BoardToday> createState() => _BoardTodayState();
}

class _BoardTodayState extends State<BoardToday> {
  final ValueNotifier<bool> isShowingAll = ValueNotifier(false);

  @override
  void dispose() {
    isShowingAll.dispose();
    super.dispose();
  }

  /// The front of the race. You are always in it, wherever you come.
  List<FriendProfile> shown({required bool isAll}) {
    final runners = widget.race.runners;
    if (isAll || runners.length <= BoardToday.mostLanes) return runners;
    final front = runners.take(BoardToday.mostLanes).toList();
    if (front.any((runner) => runner.isMe)) return front;
    return [...front.take(BoardToday.mostLanes - 1), widget.race.me];
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final race = widget.race;
    final most = race.runners.first.todayCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: WholeWords(
                  race.chase(l10n),
                  style: AppType.number(31, color: theme.ink),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(l10n.today, style: AppType.meta(theme.ink2)),
          ],
        ),
        const SizedBox(height: 9),
        ValueListenableBuilder<bool>(
          valueListenable: isShowingAll,
          builder: (context, isAll, _) {
            final runners = shown(isAll: isAll);
            return LayoutBuilder(
              builder: (context, constraints) {
                // One scale for everyone, set by whoever is in front.
                final width = BoardLane.laneWidthIn(constraints.maxWidth);
                final pitch = most < 2
                    ? BoardLane.widestPitch
                    : math.min(
                        BoardLane.widestPitch,
                        (width - BoardLane.side * 2 - BoardLane.markWidth) /
                            (most - 1),
                      );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    for (final runner in runners)
                      BoardLane(
                        key: ValueKey(runner.uid),
                        runner: runner,
                        marks: runner.isMe
                            ? widget.myMarks
                            : List.filled(runner.todayCount, RepMark.counted),
                        reps: runner.todayCount,
                        toGo: runner.isMe ? most - runner.todayCount : 0,
                        pitch: pitch,
                        onTap: runner.isMe ? null : () => widget.onOpen(runner),
                      ),
                    if (runners.length < race.runners.length)
                      PushlogButton(
                        label: l10n.boardEveryone(race.runners.length),
                        tone: ButtonTone.quiet,
                        size: ButtonSize.small,
                        onPressed: () => isShowingAll.value = true,
                      ),
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }
}
