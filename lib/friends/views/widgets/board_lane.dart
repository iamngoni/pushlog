//
//  pushlog
//  board_lane.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/utils/text_width.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';
import 'package:pushlog/core/views/widgets/portrait.dart';
import 'package:pushlog/core/views/widgets/press_feedback.dart';
import 'package:pushlog/core/views/widgets/rep_lane.dart';
import 'package:pushlog/core/views/widgets/rep_lane_geometry.dart';
import 'package:pushlog/friends/models/friend_profile.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// One person's day on the board. Yours goes on as ticks, as far as
/// whoever is in front.
class BoardLane extends StatelessWidget {
  const BoardLane({
    required this.runner,
    required this.marks,
    required this.reps,
    required this.toGo,
    required this.pitch,
    this.onTap,
    this.height = 54,
    super.key,
  });

  final FriendProfile runner;
  final List<RepMark> marks;
  final int reps;
  final int toGo;

  /// Shared by the whole board, so a longer lane is always more reps.
  final double pitch;

  final VoidCallback? onTap;
  final double height;

  static const double portrait = 42;
  static const double numberWidth = 48;
  static const double widestPitch = 5.85;
  static const double markWidth = 2.8;
  static const double side = 4;

  /// Room over the marks for a name.
  static const double namesHeight = 30;

  static double laneWidthIn(double width) =>
      width - portrait - 10 - numberWidth;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final name = runner.isMe ? l10n.raceMe : runner.label;
    final row = SizedBox(
      height: height,
      child: Row(
        children: [
          Portrait(
            initials: runner.initials,
            photoUrl: runner.photoUrl,
            size: portrait,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) =>
                  buildLane(context, constraints.maxWidth, name),
            ),
          ),
          SizedBox(
            width: numberWidth,
            child: Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(left: 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: BigNumber(
                    formatCount(reps),
                    size: 28,
                    color: theme.ink,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    final spoken = l10n.raceSpoken(name, reps);
    final open = onTap;
    return open == null
        ? Semantics(label: spoken, excludeSemantics: true, child: row)
        : PressFeedback(
            onTap: open,
            scale: 0.99,
            semanticLabel: spoken,
            child: row,
          );
  }

  Widget buildLane(BuildContext context, double width, String name) {
    final theme = AppTheme.of(context);
    final geometry = RepLaneGeometry.of(
      width: width,
      sets: [reps],
      toGo: toGo,
      pitch: pitch,
      markWidth: markWidth,
      side: side,
      isFullWidth: false,
    );
    final style = AppType.note(theme.ink, weight: FontWeight.w600);
    // A short lane has its name beside it rather than spilling out of it.
    final isInside = textWidth(context, name, style) + 20 <= geometry.fillWidth;
    final left = isInside || geometry.fillWidth == 0
        ? 10.0
        : geometry.fillWidth + 8;
    final gap = '$toGo';
    final rest = geometry.trackWidth - geometry.fillWidth;
    final hasGap =
        toGo > 0 && isInside && rest >= textWidth(context, gap, style) + 12;

    return Stack(
      children: [
        RepLane(
          sets: [marks],
          toGo: toGo,
          height: height,
          pitch: pitch,
          side: side,
          top: namesHeight,
          radius: AppRadius.lane,
          flatHeight: 0.72,
          isMine: runner.isMe,
          isFullWidth: false,
        ),
        Positioned(
          left: left,
          right: 0,
          top: 6,
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: isInside && runner.isMe
                ? AppType.note(theme.onLime, weight: FontWeight.w600)
                : style,
          ),
        ),
        if (hasGap)
          Positioned(
            left: geometry.fillWidth,
            width: rest,
            top: 6,
            child: Text(
              gap,
              textAlign: TextAlign.center,
              style: AppType.note(theme.ink2, weight: FontWeight.w600),
            ),
          ),
      ],
    );
  }
}
