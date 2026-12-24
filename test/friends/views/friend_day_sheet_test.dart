//
//  pushlog
//  friend_day_sheet_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/24.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushlog/friends/models/friend_activity.dart';
import 'package:pushlog/friends/views/widgets/friend_day_sheet.dart';
import 'package:pushlog/workout/models/data/day_log.dart';

import '../../support/demo.dart';
import '../../support/demo_app.dart';
import '../../support/fonts.dart';
import '../../support/page_tester.dart';
import '../../support/screen.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('a friend sees how many, when and how, and nothing else', (
    tester,
  ) async {
    final day = DateTime(2026, 12, 21);
    // A server that tells everything there is to know about each set.
    final activity = FriendActivity.fromJson({
      'profile': Demo.me.toJson(),
      'sessions': [
        for (final session in [
          Demo.camera(Demo.at(day, 7, 4), 14),
          Demo.camera(
            Demo.at(day, 7, 9),
            12,
          ).copyWith(repMarks: const [], manualAdjustments: 2),
          Demo.hand(Demo.at(day, 7, 14), 5),
        ])
          session.toJson(),
      ],
    });
    final log = DayLog.of(day, activity.sessions);

    await tester.open(
      DemoApp(Screen('friend-day', () => FriendDaySheet(log: log))),
    );

    final said = [
      for (final text in tester.widgetList<Text>(find.byType(Text)))
        text.data ?? text.textSpan?.toPlainText(),
    ];
    const private =
        'Friends only see the count. How long a set took, how hard it was and '
        'how deep each rep went stay with whoever did it.';
    expect(said, [
      'Monday 21 December',
      'Camera and by hand',
      '31',
      '3 sets',
      'Set 1',
      '7:04 AM, camera',
      '14 reps',
      'Set 2',
      '7:09 AM, camera and 2 by hand',
      '12 reps',
      'Set 3',
      '7:14 AM, by hand',
      '5 reps',
      private,
    ]);
  });
}
