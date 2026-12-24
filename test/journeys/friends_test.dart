//
//  pushlog
//  friends_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushlog/auth/models/user_profile.dart';
import 'package:pushlog/friends/models/friend_activity.dart';
import 'package:pushlog/friends/models/friend_profile.dart';
import 'package:pushlog/friends/views/widgets/board_lane.dart';
import 'package:pushlog/friends/views/widgets/friend_session_row.dart';
import 'package:pushlog/weight/models/data/weight_entry.dart';

import '../support/demo.dart';
import '../support/fake_server.dart';
import '../support/fonts.dart';
import '../support/journey.dart';
import '../support/page_tester.dart';

void main() {
  setUpAll(loadFonts);

  UserProfile person(String name, {int today = 0, int week = 0}) => UserProfile(
    uid: name,
    username: name,
    usernameLower: name,
    todayCount: today,
    weekCount: week,
    totalAllTime: week * 10,
  );

  void befriend(FakeServer server) {
    final maya = person('maya', today: 44, week: 118);
    server
      ..people.addAll([maya, person('samtrains', today: 27, week: 96)])
      ..friends.addAll(['maya', 'samtrains'])
      ..training['maya'] = FriendActivity(
        profile: FriendProfile.fromUserProfile(maya),
        dayTotals: Demo.maya.dayTotals,
        sessions: Demo.maya.sessions,
      );
  }

  Future<Journey> openFriends(
    WidgetTester tester, {
    void Function(FakeServer server) prepare = _nobody,
  }) async {
    final app = await Journey.begin(
      tester,
      training: Demo.workout(todays: Demo.partOfToday),
      prepare: prepare,
    );
    await app.press('Friends');
    return app;
  }

  testWidgets('someone asks, is let in, and joins the board', (tester) async {
    final app = await openFriends(
      tester,
      prepare: (server) => server
        ..people.add(person('tendaim', today: 12))
        ..incoming.add('tendaim'),
    );
    app.sees('Open lanes next to yours');
    await app.press('1 request');
    app
      ..sees('tendaim wants to join you')
      ..sees('Asked today');
    await app.press('Accept and share reps');
    app.sees('You and tendaim can see each other’s reps');
    expect(app.server.friends, {'tendaim'});

    await app.swipeBack();
    app
      ..sees('You lead tendaim by 20')
      ..sees('tendaim');
  });

  testWidgets('saying no asks first', (tester) async {
    final app = await openFriends(
      tester,
      prepare: (server) => server
        ..people.add(person('tendaim'))
        ..incoming.add('tendaim'),
    );
    await app.press('1 request');
    await app.press('Decline');
    app.sees('Decline tendaim?');
    await app.press('Cancel');
    expect(app.server.incoming, {'tendaim'});
    await app.press('Decline');
    await app.press('Decline');
    expect(app.server.incoming, isEmpty);
    expect(app.server.friends, isEmpty);
    app.doesNotSee('tendaim wants to join you');
  });

  testWidgets('finding someone, asking them, and thinking better of it', (
    tester,
  ) async {
    final app = await openFriends(
      tester,
      prepare: (server) => server.people.addAll([
        person('jordanpushes'),
        person('jordan_b'),
      ]),
    );
    await app.press('Add a friend');
    await tester.enterText(find.byType(TextField), 'j');
    await tester.rest();
    app.sees('Type at least 2 letters');
    await tester.enterText(find.byType(TextField), 'nobody');
    await tester.rest();
    app.sees('No one has that username');
    await tester.enterText(find.byType(TextField), 'jordanp');
    await tester.rest();
    app.doesNotSee('jordan_b');

    await app.press('Send request');
    app
      ..sees('Request sent to jordanpushes')
      ..sees('Waiting');
    expect(app.server.outgoing, {'jordanpushes'});

    await app.press('Cancel');
    await app.press('Keep it');
    expect(app.server.outgoing, {'jordanpushes'});
    await app.press('Cancel');
    await app.press('Cancel request');
    expect(app.server.outgoing, isEmpty);
    app.sees('Send request');
  });

  testWidgets('a friend’s page, and leaving each other’s boards', (
    tester,
  ) async {
    final app = await openFriends(tester, prepare: befriend);
    app
      ..sees('12 reps to catch maya')
      ..sees('maya leads the week');
    await tester.tap(find.byType(BoardLane).first);
    await tester.rest();
    app.sees('maya’s sessions');

    // Yesterday: a set by camera and one by hand. How hard they were is
    // nobody's business but maya's.
    await tester.tap(find.byType(FriendSessionRow).at(1));
    await tester.rest();
    app
      ..sees('6:50 AM, camera')
      ..sees('6:58 AM, by hand');
    expect(find.textContaining('bpm'), findsNothing);
    expect(find.textContaining('kcal'), findsNothing);
    expect(find.textContaining('a rep'), findsNothing);
    await app.swipeBack();

    await app.pressIcon('Remove or report');
    await app.press('Remove');
    app.sees('Remove maya?');
    await app.press('Remove');
    expect(app.server.friends, {'samtrains'});
    app
      ..sees('You lead samtrains by 5')
      ..doesNotSee('maya');
  });

  testWidgets('reporting blocks as well', (tester) async {
    final app = await openFriends(tester, prepare: befriend);
    await app.press('Add a friend');
    await app.press('Report');
    app.sees('Report and block samtrains?');
    await app.press('Report and block');
    app.sees('Reported and blocked');
    expect(app.server.reported, {'samtrains'});
    expect(app.server.friends, {'maya'});

    await tester.enterText(find.byType(TextField), 'samtrains');
    await tester.rest();
    app.sees('No one has that username');
  });

  testWidgets('no signal is said out loud, and trying again works', (
    tester,
  ) async {
    final app = await openFriends(tester, prepare: befriend);
    app.server.isReachable = false;
    await tester.tap(find.byType(BoardLane).first);
    await tester.rest();
    app.sees('maya’s days didn’t load');
    await app.pressIcon('Remove or report');
    await app.press('Remove');
    await app.press('Remove');
    app.sees('That didn’t work');

    app.server.isReachable = true;
    await app.press('Try again');
    app.sees('maya’s sessions');

    app.server.isReachable = false;
    await app.open();
    app.sees('Can’t reach your friends');
    app.server.isReachable = true;
    await app.press('Try again');
    app.sees('maya is 12 ahead');
  });

  testWidgets('friends who share it show how their weight is moving', (
    tester,
  ) async {
    final app = await openFriends(
      tester,
      prepare: (server) {
        befriend(server);
        server.weightBoard.addAll(const [
          FriendWeighIn(
            uid: 'maya',
            username: 'maya',
            goal: 'lose',
            signedChangeGrams: -900,
            weighInCount: 5,
          ),
          FriendWeighIn(
            uid: 'samtrains',
            username: 'samtrains',
            goal: 'gain',
            signedChangeGrams: 400,
            weighInCount: 3,
            latestWeightGrams: 78900,
          ),
        ]);
      },
    );
    app
      ..sees('Losing, 5 weigh-ins')
      ..sees('−0.9 kg')
      ..sees('Gaining, now 78.9 kg')
      ..sees('+0.4 kg');
  });
}

void _nobody(FakeServer server) {}
