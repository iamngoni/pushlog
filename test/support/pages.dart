//
//  pushlog
//  pages.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushlog/app/views/pages/home_page.dart';
import 'package:pushlog/app/views/pages/load_failed_page.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/auth/views/pages/account_blocked_page.dart';
import 'package:pushlog/auth/views/pages/account_deleted_page.dart';
import 'package:pushlog/auth/views/pages/username_page.dart';
import 'package:pushlog/auth/views/pages/welcome_page.dart';
import 'package:pushlog/friends/state/friends_cubit.dart';
import 'package:pushlog/friends/views/pages/add_friend_page.dart';
import 'package:pushlog/friends/views/pages/friend_page.dart';
import 'package:pushlog/friends/views/widgets/friend_session_row.dart';
import 'package:pushlog/live/models/count_request.dart';
import 'package:pushlog/live/models/counting_step.dart';
import 'package:pushlog/live/state/counting/counting_bloc.dart';
import 'package:pushlog/live/views/widgets/counting_view.dart';
import 'package:pushlog/training/views/pages/plan_page.dart';
import 'package:pushlog/training/views/pages/plan_setup_page.dart';
import 'package:pushlog/weight/views/pages/weight_page.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

import 'demo.dart';
import 'screen.dart';

Act tapText(String text) => (tester) async {
  final words = find.text(text).first;
  await reveal(tester, words);
  await tester.tap(words);
  await settle(tester);
};

/// Scrolls to something a short screen has pushed out of sight.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  if (finder.hitTestable().evaluate().isNotEmpty) return;
  await tester.ensureVisible(finder);
  await settle(tester);
}

Act openTab(String label, [Act? then]) => (tester) async {
  await tester.tap(find.text(label).last);
  await settle(tester);
  await then?.call(tester);
};

Future<void> settle(WidgetTester tester) async {
  for (var frame = 0; frame < 12; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 60)),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

HomePage home() => HomePage(uid: Demo.me.uid);

/// Every page of the app, in the order someone meets them.
final List<Screen> pages = [
  const Screen('welcome', WelcomePage.new, auth: AuthSignedOut()),
  const Screen(
    'welcome-problem',
    WelcomePage.new,
    auth: AuthSignedOut(message: 'Google sign-in was interrupted. Try again.'),
  ),
  Screen(
    'username',
    () => const UsernamePage(
      state: AuthNeedsUsername(uid: 'alex', email: 'alex@example.com'),
    ),
    then: (tester) async {
      await tester.enterText(find.byType(TextField), 'alexmoves');
      await settle(tester);
    },
  ),
  Screen(
    'blocked',
    () => const AccountBlockedPage(
      message: 'Could not reach Pushlog. Check your connection and try again.',
    ),
  ),
  const Screen('deleted', AccountDeletedPage.new, auth: AuthDeleted()),
  Screen('load-failed', () => LoadFailedPage(onRetry: () {})),
  const Screen('setup-1', PlanSetupPage.new, workout: fresh, then: pickBest),
  Screen(
    'setup-1-knees',
    PlanSetupPage.new,
    workout: fresh,
    then: tapText('I can’t do one yet'),
  ),
  Screen(
    'setup-2',
    PlanSetupPage.new,
    workout: fresh,
    then: (tester) async {
      await pickBest(tester);
      await tapText('24 is my best')(tester);
    },
  ),
  const Screen('setup-3', PlanSetupPage.new, workout: fresh, then: toPlan),
  Screen(
    'setup-3-goal',
    PlanSetupPage.new,
    workout: fresh,
    then: (tester) async {
      await toPlan(tester);
      await tapText('Goal')(tester);
    },
  ),
  Screen(
    'setup-3-target',
    PlanSetupPage.new,
    workout: fresh,
    then: (tester) async {
      await toPlan(tester);
      await tapText('Target')(tester);
    },
  ),
  Screen(
    'time',
    PlanSetupPage.new,
    workout: fresh,
    then: (tester) async {
      await tapText('10 is my best')(tester);
      final time = find.textContaining('7:00').first;
      await reveal(tester, time);
      await tester.tap(time);
      await settle(tester);
    },
  ),
  Screen(
    'plan',
    PlanPage.new,
    workout: () => Demo.workout(todays: Demo.partOfToday),
  ),
  Screen(
    'plan-days',
    PlanPage.new,
    workout: () => Demo.workout(todays: Demo.partOfToday),
    then: tapText('Days'),
  ),
  const Screen('today-start', home, workout: Demo.workout),
  Screen(
    'today',
    home,
    workout: () => Demo.workout(todays: Demo.partOfToday),
  ),
  Screen(
    'today-adding',
    home,
    workout: () => Demo.workout(todays: Demo.partOfToday),
    then: (tester) async {
      final handle = find.byWidgetPredicate(
        (widget) => widget.runtimeType.toString() == 'SlideHandle',
      );
      final hold = await tester.startGesture(tester.getCenter(handle.first));
      await hold.moveBy(const Offset(30, 0));
      await hold.moveBy(const Offset(90, 0));
      await settle(tester);
      await hold.up();
      await settle(tester);
    },
  ),
  Screen(
    'today-done',
    home,
    workout: () => Demo.workout(todays: Demo.allOfToday),
    friends: () => Demo.friends(mine: 42),
  ),
  Screen(
    'today-extra',
    home,
    workout: () => Demo.workout(todays: Demo.allOfToday),
    friends: () => Demo.friends(mine: 42),
    then: tapText('Extra reps'),
  ),
  Screen(
    'rest',
    home,
    workout: () => Demo.workout(days: Demo.otherDays),
    friends: () => Demo.friends(mine: 0),
  ),
  Screen(
    'plan-finished',
    home,
    workout: () => Demo.workout(
      plan: Demo.plan(
        start: Demo.today.subtract(const Duration(days: 90)),
      ),
    ),
  ),
  Screen(
    'position',
    () => const CountingView(request: CountRequest.set(number: 3, target: 10)),
    counting: () => const CountingState(
      step: CountingStep.position,
      hasFace: true,
      isFlat: true,
      hold: 0.6,
    ),
  ),
  Screen(
    'position-floor',
    () => const CountingView(request: CountRequest.set(number: 3, target: 10)),
    counting: () => const CountingState(
      step: CountingStep.position,
      isFlat: false,
    ),
  ),
  Screen(
    'counting-up',
    () => const CountingView(request: CountRequest.set(number: 3, target: 10)),
    counting: () => CountingState(
      step: CountingStep.counting,
      marks: Demo.marks(6, seed: 4),
      elapsed: const Duration(seconds: 19),
      heartRate: 128,
    ),
  ),
  Screen(
    'counting-down',
    () => const CountingView(request: CountRequest.set(number: 3, target: 10)),
    counting: () => CountingState(
      step: CountingStep.counting,
      marks: Demo.marks(6, seed: 4),
      elapsed: const Duration(seconds: 21),
      heartRate: 128,
      isDown: true,
      closeness: 1.9,
    ),
  ),
  Screen(
    'counting-lost',
    () => const CountingView(request: CountRequest.set(number: 3, target: 10)),
    counting: () => CountingState(
      step: CountingStep.counting,
      marks: Demo.marks(6, seed: 4),
      elapsed: const Duration(seconds: 24),
      isFaceLost: true,
    ),
  ),
  Screen(
    'review',
    () => const CountingView(request: CountRequest.set(number: 3, target: 10)),
    workout: () => Demo.workout(todays: Demo.partOfToday),
    counting: () => CountingState(
      step: CountingStep.review,
      marks: Demo.marks(10, seed: 6),
      elapsed: const Duration(seconds: 31),
      heartRate: 131,
      calories: 5,
      effort: 7,
      endedAt: Demo.at(Demo.today, 7, 24),
    ),
  ),
  Screen(
    'history',
    home,
    workout: () => Demo.workout(todays: Demo.partOfToday),
    then: openTab('History'),
  ),
  Screen(
    'history-day',
    home,
    workout: () => Demo.workout(todays: Demo.partOfToday),
    then: openTab('History', (tester) async {
      await tester.tap(find.text('Today').last, warnIfMissed: false);
      await settle(tester);
      final row = find.byWidgetPredicate(
        (widget) => widget.runtimeType.toString() == 'DayRow',
      );
      await openTab('History')(tester);
      await tester.tap(row.at(1));
      await settle(tester);
    }),
  ),
  Screen(
    'weight',
    WeightPage.new,
    workout: () => Demo.workout(todays: Demo.partOfToday),
  ),
  Screen(
    'weight-none',
    WeightPage.new,
    weight: () => Demo.weight(isEmpty: true),
  ),
  Screen('weight-log', WeightPage.new, then: tapText('Log weight')),
  Screen(
    'friends',
    home,
    workout: () => Demo.workout(todays: Demo.partOfToday),
    then: openTab('Friends'),
  ),
  Screen(
    'friends-alone',
    home,
    workout: () => Demo.workout(todays: Demo.partOfToday),
    friends: () => FriendsState(
      leaderboard: [Demo.board()[1]],
    ),
    then: openTab('Friends'),
  ),
  Screen(
    'friend',
    () => FriendPage(friend: Demo.board().first),
    workout: () => Demo.workout(todays: Demo.partOfToday),
  ),
  Screen(
    'friend-day',
    () => FriendPage(friend: Demo.board().first),
    workout: () => Demo.workout(todays: Demo.partOfToday),
    then: (tester) async {
      await reveal(tester, find.byType(FriendSessionRow).at(1));
      await tester.tap(find.byType(FriendSessionRow).at(1));
      await settle(tester);
    },
  ),
  const Screen('friend-add', AddFriendPage.new, friends: Demo.friends),
  Screen(
    'today-long-names',
    home,
    workout: () => Demo.workout(todays: Demo.partOfToday),
    friends: Demo.longNamed,
  ),
  Screen(
    'today-done-long-names',
    home,
    workout: () => Demo.workout(todays: Demo.allOfToday),
    friends: () => Demo.longNamed(mine: 42),
  ),
  Screen(
    'friends-long-names',
    home,
    workout: () => Demo.workout(todays: Demo.partOfToday),
    friends: Demo.longNamed,
    then: openTab('Friends'),
  ),
  Screen(
    'friend-long-name',
    () => FriendPage(friend: Demo.board(names: Demo.longNames).first),
    workout: () => Demo.workout(todays: Demo.partOfToday),
  ),
  const Screen(
    'friend-add-long-names',
    AddFriendPage.new,
    friends: Demo.longNamed,
  ),
  Screen(
    'you',
    home,
    workout: () => Demo.workout(todays: Demo.partOfToday),
    then: openTab('You'),
  ),
  Screen(
    'you-2',
    home,
    workout: () => Demo.workout(todays: Demo.partOfToday),
    then: openTab('You', (tester) async {
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -620),
        warnIfMissed: false,
      );
      await settle(tester);
    }),
  ),
  Screen(
    'you-3',
    home,
    workout: () => Demo.workout(todays: Demo.partOfToday),
    then: openTab('You', (tester) async {
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -2000),
        warnIfMissed: false,
      );
      await settle(tester);
    }),
  ),
];

WorkoutLoaded fresh() => Demo.workout(
  isNew: true,
  preferences: const WorkoutPreferences(),
);

/// Slides the first step's marks along to 24.
Future<void> pickBest(WidgetTester tester) async {
  final slider = find.byWidgetPredicate(
    (widget) => widget.runtimeType.toString() == 'RepSlider',
  );
  await reveal(tester, slider);
  final box = tester.renderObject<RenderBox>(slider);
  // The middle of the 24th of 60 marks.
  final x = 16 + (box.size.width - 32) * 23.5 / 60;
  await tester.tapAt(box.localToGlobal(Offset(x, box.size.height / 2)));
  await settle(tester);
}

Future<void> toPlan(WidgetTester tester) async {
  await pickBest(tester);
  await tapText('24 is my best')(tester);
  await tapText('Show my plan')(tester);
}
