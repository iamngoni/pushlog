//
//  pushlog
//  race_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/auth/models/user_profile.dart';
import 'package:pushlog/friends/models/friend_profile.dart';
import 'package:pushlog/friends/models/race.dart';
import 'package:pushlog/friends/models/race_standing.dart';

void main() {
  const me = UserProfile(uid: 'alex', username: 'alexmoves');

  FriendProfile friend(String name, int reps) => FriendProfile(
    uid: name,
    label: name,
    username: name,
    todayCount: reps,
  );

  Race race(int mine, List<FriendProfile> board) => Race.of(
    me: me,
    board: board,
    todayCount: mine,
    weekCount: mine,
    totalAllTime: mine,
  );

  test('the rival is whoever leads', () {
    final standing = race(32, [friend('maya', 44), friend('sam', 27)]);
    expect(standing.rival?.uid, 'maya');
    expect(standing.gap, 12);
    expect(standing.rank, 2);
    expect(standing.standing, RaceStanding.behind);
  });

  test('in front, the rival is the one closest behind', () {
    final standing = race(50, [friend('maya', 44), friend('sam', 27)]);
    expect(standing.rival?.uid, 'maya');
    expect(standing.gap, 6);
    expect(standing.standing, RaceStanding.ahead);
  });

  test('the board can be older than the set just finished', () {
    const stale = FriendProfile(
      uid: 'alex',
      label: 'alexmoves',
      username: 'alexmoves',
      todayCount: 5,
      isMe: true,
    );
    final standing = race(42, [stale, friend('maya', 44)]);
    expect(standing.mine, 42);
    expect(standing.runners, hasLength(2));
  });

  test('says so when there is nobody to race', () {
    expect(race(10, const []).standing, RaceStanding.alone);
    expect(race(0, [friend('maya', 0)]).standing, RaceStanding.notStarted);
    expect(race(9, [friend('maya', 9)]).standing, RaceStanding.level);
  });

  Glados2(
    any.intInRange(0, 200),
    any.listWithLengthInRange(0, 12, any.intInRange(0, 200)),
  ).test('everyone runs once, most reps first', (mine, others) {
    final standing = race(mine, [
      for (final (index, reps) in others.indexed) friend('friend$index', reps),
    ]);
    final scores = [for (final runner in standing.runners) runner.todayCount];
    expect(standing.runners, hasLength(others.length + 1));
    expect(standing.runners.where((runner) => runner.isMe), hasLength(1));
    expect(scores, [...scores]..sort((a, b) => b.compareTo(a)));
    expect(standing.rank, inInclusiveRange(1, others.length + 1));

    // The gap is what it takes to draw level with the best of the others.
    if (others.isEmpty) return;
    final best = others.reduce((a, b) => a > b ? a : b);
    expect(standing.theirs, best);
    expect(standing.gap, (best - mine).abs());
    expect(standing.standing == RaceStanding.behind, best > mine);
  });
}
