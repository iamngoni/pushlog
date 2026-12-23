import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/app/app_routes.dart';
import 'package:pushlog/auth/models/user_profile.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/views/widgets/loading_marks.dart';
import 'package:pushlog/core/views/widgets/lock_note.dart';
import 'package:pushlog/friends/models/friend_profile.dart';
import 'package:pushlog/friends/models/race.dart';
import 'package:pushlog/friends/state/friends_cubit.dart';
import 'package:pushlog/friends/views/pages/add_friend_page.dart';
import 'package:pushlog/friends/views/pages/friend_page.dart';
import 'package:pushlog/friends/views/widgets/board_today.dart';
import 'package:pushlog/friends/views/widgets/board_week.dart';
import 'package:pushlog/friends/views/widgets/friends_alone.dart';
import 'package:pushlog/friends/views/widgets/friends_header.dart';
import 'package:pushlog/friends/views/widgets/race_offline.dart';
import 'package:pushlog/friends/views/widgets/weigh_in_board.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/weight/state/weight_cubit.dart';
import 'package:pushlog/weight/state/weight_state.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// Everyone's reps next to yours: today, this week, and since the start.
class FriendsPage extends StatefulWidget {
  const FriendsPage({required this.day, super.key});

  final DateTime day;

  @override
  State<FriendsPage> createState() => _FriendsPageState();
}

class _FriendsPageState extends State<FriendsPage> {
  static const double above = 2;
  static const double below = 20;

  @override
  void initState() {
    super.initState();
    unawaited(context.read<WeightCubit>().loadBoard());
  }

  Future<void> refresh() async {
    final auth = context.read<AuthCubit>().state;
    final workout = context.read<WorkoutBloc>().state;
    if (auth is! AuthAuthenticated || workout is! WorkoutLoaded) return;
    await Future.wait([
      context.read<FriendsCubit>().load(
        me: auth.profile,
        todayCount: workout.todayCount,
        weekCount: workout.weekCount,
        totalAllTime: workout.totalAllTime,
      ),
      context.read<WeightCubit>().loadBoard(),
    ]);
  }

  void openAdd({bool isSearching = false}) => unawaited(
    AppRoutes.push<void>(
      context,
      (_) => AddFriendPage(isSearching: isSearching),
    ),
  );

  void openFriend(FriendProfile friend) => unawaited(
    AppRoutes.push<void>(context, (_) => FriendPage(friend: friend)),
  );

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final workout = context.watch<WorkoutBloc>().state;
    final friends = context.watch<FriendsCubit>().state;
    if (auth is! AuthAuthenticated || workout is! WorkoutLoaded) {
      return const SizedBox.shrink();
    }
    final hasLoaded = friends.leaderboard.isNotEmpty;
    final isAlone = hasLoaded && friends.friendIds.isEmpty;

    return LayoutBuilder(
      builder: (context, constraints) => CustomScrollView(
        // Pulling down has to work on a page with nothing to scroll.
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          CupertinoSliverRefreshControl(onRefresh: refresh),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppLayout.side,
              above,
              AppLayout.side,
              below,
            ),
            sliver: isAlone
                ? SliverToBoxAdapter(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: math.max(
                          0,
                          constraints.maxHeight - above - below,
                        ),
                      ),
                      child: FriendsAlone(
                        me: auth.profile,
                        marks: workout.marksOn(widget.day),
                        reps: workout.countOn(widget.day),
                        requests: friends.incomingRequests.length,
                        onAdd: openAdd,
                        onSearch: () => openAdd(isSearching: true),
                      ),
                    ),
                  )
                : SliverList.list(
                    children: [
                      FriendsHeader(
                        requests: friends.incomingRequests.length,
                        onAdd: openAdd,
                      ),
                      const SizedBox(height: 14),
                      if (hasLoaded)
                        ...buildBoard(auth.profile, workout, friends)
                      else if (friends.error != null && !friends.isLoading)
                        RaceOffline(onRetry: () => unawaited(refresh()))
                      else
                        const Padding(
                          padding: EdgeInsets.only(top: 60),
                          child: Center(child: LoadingMarks()),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  List<Widget> buildBoard(
    UserProfile me,
    WorkoutLoaded workout,
    FriendsState friends,
  ) {
    Race raceOver(LeaderboardPeriod period) => Race.of(
      me: me,
      board: friends.leaderboard,
      todayCount: workout.countOn(widget.day),
      weekCount: workout.weekCount,
      totalAllTime: workout.totalAllTime,
      period: period,
    );
    return [
      BoardToday(
        race: raceOver(LeaderboardPeriod.today),
        myMarks: workout.marksOn(widget.day),
        onOpen: openFriend,
      ),
      BoardWeek(
        race: raceOver(LeaderboardPeriod.week),
        onOpen: openFriend,
      ),
      BlocBuilder<WeightCubit, WeightState>(
        builder: (context, weight) => WeighInBoard(
          friends: weight.board,
          unit: weight.settings.unit,
          hasFailed: weight.boardError != null,
        ),
      ),
      const SizedBox(height: 14),
      LockNote(context.l10n.friendsPrivate),
    ];
  }
}
