//
//  pushlog
//  weigh_in_board.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/section_heading.dart';
import 'package:pushlog/friends/state/friends_cubit.dart';
import 'package:pushlog/friends/views/widgets/weigh_in_row.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/weight/models/data/weight_entry.dart';
import 'package:pushlog/weight/models/data/weight_settings.dart';

/// Friends who chose to share how their weight is moving.
class WeighInBoard extends StatelessWidget {
  const WeighInBoard({
    required this.friends,
    required this.unit,
    required this.hasFailed,
    super.key,
  });

  final List<FriendWeighIn> friends;
  final WeightUnit unit;
  final bool hasFailed;

  /// Smaller changes than this do not fill the height of a row.
  static const int smallestRange = 1000;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final photos = {
      for (final friend in context.watch<FriendsCubit>().state.leaderboard)
        friend.uid: friend.photoUrl,
    };
    final most = friends
        .map((friend) => friend.signedChangeGrams.abs())
        .fold(smallestRange, math.max);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(
          l10n.weighIns,
          fact: friends.isEmpty ? null : l10n.weighInsSpan,
        ),
        if (friends.isEmpty)
          Text(
            hasFailed ? l10n.weighInsOffline : l10n.weighInsEmpty,
            style: AppType.detail(theme.ink2),
          )
        else ...[
          ColoredBox(color: theme.line, child: const SizedBox(height: 1)),
          for (final (index, friend) in friends.indexed)
            WeighInRow(
              friend: friend,
              photoUrl: photos[friend.uid],
              unit: unit,
              slope: friend.signedChangeGrams / most,
              hasRule: index < friends.length - 1,
            ),
        ],
      ],
    );
  }
}
