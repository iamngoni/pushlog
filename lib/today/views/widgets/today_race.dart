//
//  pushlog
//  today_race.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/friends/models/race.dart';
import 'package:pushlog/friends/state/friends_cubit.dart';
import 'package:pushlog/friends/views/widgets/race_block.dart';
import 'package:pushlog/friends/views/widgets/race_offline.dart';
import 'package:pushlog/today/models/day_outlook.dart';
import 'package:pushlog/today/views/widgets/done_race.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// Where today's reps put you among your friends.
class TodayRace extends StatelessWidget {
  const TodayRace({
    required this.outlook,
    required this.onOpen,
    this.adding = 0,
    this.onExtra,
    super.key,
  });

  final DayOutlook outlook;

  /// Reps chosen with the handle and not saved yet.
  final int adding;

  final VoidCallback onOpen;

  /// Given on a finished day, when the race shrinks to one line beside a
  /// button for more reps.
  final VoidCallback? onExtra;

  @override
  Widget build(BuildContext context) {
    final extra = onExtra;
    final me = context.select<AuthCubit, AuthAuthenticated?>(
      (cubit) => switch (cubit.state) {
        final AuthAuthenticated state => state,
        _ => null,
      },
    );
    final state = context.watch<WorkoutBloc>().state;
    if (me == null || state is! WorkoutLoaded) return const SizedBox.shrink();

    return BlocBuilder<FriendsCubit, FriendsState>(
      builder: (context, friends) {
        final isUnknown = friends.leaderboard.isEmpty;
        final race = Race.of(
          me: me.profile,
          board: friends.leaderboard,
          todayCount: outlook.reps + adding,
          weekCount: state.weekCount + adding,
          totalAllTime: state.totalAllTime + adding,
        );
        if (extra != null) {
          return DoneRace(
            race: isUnknown ? null : race,
            onOpen: onOpen,
            onExtra: extra,
          );
        }
        if (isUnknown) {
          // Keeps its place, so nothing below moves when it arrives.
          return friends.isLoading || friends.error == null
              ? const SizedBox(height: 108)
              : RaceOffline(
                  onRetry: () => context.read<FriendsCubit>().load(
                    me: me.profile,
                    todayCount: outlook.reps,
                    weekCount: state.weekCount,
                    totalAllTime: state.totalAllTime,
                  ),
                );
        }
        return RaceBlock(
          race: race,
          isPreview: adding > 0,
          myMarks: [
            ...outlook.log.marks,
            for (var rep = 0; rep < adding; rep++) RepMark.byHand,
          ],
          onOpen: onOpen,
        );
      },
    );
  }
}
