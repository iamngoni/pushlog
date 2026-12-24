//
//  pushlog
//  race_row.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';
import 'package:pushlog/core/views/widgets/portrait.dart';
import 'package:pushlog/core/views/widgets/rep_lane.dart';
import 'package:pushlog/friends/models/friend_profile.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// A face, a lane and a number.
class RaceRow extends StatelessWidget {
  const RaceRow({
    required this.runner,
    required this.sets,
    required this.reps,
    required this.toGo,
    required this.isMine,
    super.key,
  });

  RaceRow.friend({
    required FriendProfile friend,
    required int reps,
    required int toGo,
    Key? key,
  }) : this(
         runner: friend,
         sets: [List.filled(reps, RepMark.counted)],
         reps: reps,
         toGo: toGo,
         isMine: false,
         key: key,
       );

  RaceRow.mine({
    required FriendProfile me,
    required List<RepMark> marks,
    required int reps,
    required int toGo,
    Key? key,
  }) : this(
         runner: me,
         sets: [marks],
         reps: reps,
         toGo: toGo,
         isMine: true,
         key: key,
       );

  final FriendProfile runner;
  final List<List<RepMark>> sets;
  final int reps;
  final int toGo;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    return SizedBox(
      height: 32,
      child: Row(
        children: [
          Portrait(
            initials: runner.initials,
            photoUrl: runner.photoUrl,
            size: 30,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: RepLane(sets: sets, toGo: toGo, height: 30, isMine: isMine),
          ),
          const SizedBox(width: 9),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 24),
            child: BigNumber('$reps', size: 23, color: theme.ink),
          ),
        ],
      ),
    );
  }
}
