//
//  pushlog
//  race.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pushlog/auth/models/user_profile.dart';
import 'package:pushlog/friends/models/friend_profile.dart';
import 'package:pushlog/friends/models/race_standing.dart';

part 'race.freezed.dart';

/// You against your friends, for one stretch of time.
///
/// The rival is whoever leads. When that is you, it is whoever is closest
/// behind, because that is the only person who can take it from you.
@freezed
abstract class Race with _$Race {
  const factory Race({
    required LeaderboardPeriod period,

    /// Everyone, you included, most reps first.
    required List<FriendProfile> runners,
    required FriendProfile me,
    FriendProfile? rival,
  }) = _Race;

  const Race._();

  /// Your own numbers come from the phone rather than from [board], which
  /// was loaded before the set you have just finished.
  factory Race.of({
    required UserProfile me,
    required Iterable<FriendProfile> board,
    required int todayCount,
    required int weekCount,
    required int totalAllTime,
    LeaderboardPeriod period = LeaderboardPeriod.today,
  }) {
    final mine = FriendProfile.fromUserProfile(
      me,
      isMe: true,
      todayCount: todayCount,
      weekCount: weekCount,
      totalAllTime: totalAllTime,
    );
    final friends = [
      for (final entry in board)
        if (!entry.isMe && entry.uid != me.uid) entry,
    ]..sort((a, b) => compareLeaderboardEntries(a, b, period));
    return Race(
      period: period,
      me: mine,
      rival: friends.firstOrNull,
      runners: [mine, ...friends]
        ..sort((a, b) => compareLeaderboardEntries(a, b, period)),
    );
  }

  int get mine => me.scoreFor(period);

  int get theirs => rival?.scoreFor(period) ?? 0;

  /// Reps between the two, whoever is in front.
  int get gap => (theirs - mine).abs();

  /// Shared places count once each: two people on 40 are both 1st.
  int get rank => competitionRank(runners, me, period);

  RaceStanding get standing {
    if (rival == null) return RaceStanding.alone;
    if (mine == 0 && theirs == 0) return RaceStanding.notStarted;
    if (theirs > mine) return RaceStanding.behind;
    if (theirs == mine) return RaceStanding.level;
    return RaceStanding.ahead;
  }
}
