//
//  pushlog
//  open_lane.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/views/widgets/press_feedback.dart';
import 'package:pushlog/core/views/widgets/rep_lane.dart';
import 'package:pushlog/friends/views/widgets/board_lane.dart';
import 'package:pushlog/l10n/l10n.dart';

/// A lane nobody is in yet. Tap it to put someone there.
class OpenLane extends StatelessWidget {
  const OpenLane({required this.height, required this.onTap, super.key});

  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    return PressFeedback(
      onTap: onTap,
      scale: 0.99,
      semanticLabel: context.l10n.addFriend,
      child: Row(
        children: [
          Container(
            width: BoardLane.portrait,
            height: BoardLane.portrait,
            decoration: BoxDecoration(
              color: theme.slot,
              shape: BoxShape.circle,
            ),
            child: Icon(AppIcons.plus, size: 18, color: theme.ink2),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => RepLane(
                sets: const [],
                toGo:
                    ((constraints.maxWidth - BoardLane.side * 2) /
                            BoardLane.widestPitch)
                        .floor(),
                height: height,
                pitch: BoardLane.widestPitch,
                side: BoardLane.side,
                radius: AppRadius.lane,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
