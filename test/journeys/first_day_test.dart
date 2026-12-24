//
//  pushlog
//  first_day_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushlog/auth/models/user_profile.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/rep_slider.dart';

import '../support/demo.dart';
import '../support/fonts.dart';
import '../support/journey.dart';
import '../support/page_tester.dart';

void main() {
  setUpAll(loadFonts);

  final today = Demo.today.weekday;

  /// `Wed`, from 1 for Monday.
  String nameOf(int weekday) => formatWeekday(DateTime(2026, 1, 4 + weekday));

  Future<void> claim(Journey app, String username) async {
    app.sees('Pick a username');
    await app.tester.enterText(find.byType(TextField), username);
    await app.tester.rest();
    await app.press('Use @$username');
  }

  /// Slides to 24 on the first step.
  Future<void> pickBest(Journey app) async {
    final box = app.tester.getRect(find.byType(RepSlider));
    await app.tester.tapAt(
      Offset(box.left + 16 + (box.width - 32) * 23.5 / 60, box.center.dy),
    );
    await app.tester.rest();
    app.sees('24 is my best');
  }

  /// Trains today and two days after it, whatever day it is.
  Future<void> pickDays(Journey app) async {
    app.sees('Which days suit you?');
    final wanted = {
      for (final ahead in const [0, 2, 4]) (today - 1 + ahead) % 7 + 1,
    };
    const offered = {DateTime.monday, DateTime.wednesday, DateTime.friday};
    // Adds before it takes away, so there are always enough.
    for (final day in wanted.difference(offered)) {
      await app.press(nameOf(day));
    }
    for (final day in offered.difference(wanted)) {
      await app.press(nameOf(day));
    }
    app.sees('3 days a week');
  }

  testWidgets(
    'from the front door to the first set',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final app = await Journey.begin(tester, isSignedIn: false);
      app
        ..sees('Continue with Google')
        ..sees('Friends see your username and photo, not your email.');
      await app.press('Continue with Apple');
      await claim(app, 'alexmoves');
      expect(app.server.me.username, 'alexmoves');

      app.sees('How many push-ups can you do in a row?');
      await pickBest(app);
      await app.press('24 is my best');
      await pickDays(app);
      await app.press('Show my plan');
      app
        ..sees('From 24 to 46 in 12 weeks')
        ..sees('46 is a target, not a promise.');
      await app.press('Start today with 3 sets of 12');

      app
        ..sees('Start with set 1')
        ..sees('Week 1 of 12')
        ..sees('Race a friend');
      final plan = app.settings.trainingPlan!;
      expect(isSameDay(plan.startDate, Demo.today), isTrue);
      expect(plan.profile.baselineMaxReps, 24);
      expect(app.settings.remindersEnabled, isTrue);
      expect(app.reminders.following!.reminderHour, 7);

      await app.press('Count set 1');
      await app.press('Count by hand');
      for (var rep = 0; rep < 12; rep++) {
        await tester.tapAt(const Offset(200, 300));
        await tester.pump(const Duration(milliseconds: 40));
      }
      await tester.rest();
      await app.press('End set');
      await app.press('Save 12 reps');
      app.sees('12 to go in set 2');
      expect(app.repsToday, 12);
    },
  );

  testWidgets('Apple is not offered where it is a detour', (tester) async {
    final app = await Journey.begin(tester, isSignedIn: false);
    app
      ..sees('Continue with Google')
      ..doesNotSee('Continue with Apple');
    await app.press('Continue with Google');
    app.sees('Pick a username');
  });

  testWidgets('a taken username says so, and the next one works', (
    tester,
  ) async {
    final app = await Journey.begin(
      tester,
      prepare: (server) => server.people.add(
        const UserProfile(uid: 'maya', username: 'maya', usernameLower: 'maya'),
      ),
    );
    await claim(app, 'maya');
    app.sees('That username is taken.');
    await claim(app, 'maya_k');
    app.sees('1 of 3');
  });

  testWidgets('a best can be found with the camera instead of guessed', (
    tester,
  ) async {
    final app = await Journey.begin(tester);
    await claim(app, 'alexmoves');
    await app.press('Test it now');
    await app.press('Count by hand');
    for (var rep = 0; rep < 17; rep++) {
      await tester.tapAt(const Offset(200, 300));
      await tester.pump(const Duration(milliseconds: 40));
    }
    await tester.rest();
    await app.press('That’s my best');
    app.sees('17 is my best');
    // It is how someone finds out where to start, not a workout.
    expect(app.server.snapshot?.sessions ?? const [], isEmpty);
    expect(app.watch.following, isNull);
    expect(app.health.workouts, isEmpty);
  });

  testWidgets('someone who can’t do one yet starts on their knees', (
    tester,
  ) async {
    final app = await Journey.begin(tester);
    await claim(app, 'alexmoves');
    await app.press('I can’t do one yet');
    app.sees('How many can you do on your knees?');
    await app.press('I can do full push-ups');
    app.sees('How many push-ups can you do in a row?');
    await app.press('I can’t do one yet');
    await tester.tap(find.textContaining('is my best'));
    await tester.rest();
    await pickDays(app);
    await app.press('Show my plan');
    await tester.tap(find.textContaining('Start today with'));
    await tester.rest();
    expect(app.settings.trainingPlan!.profile.isOnKnees, isTrue);
    expect(find.textContaining('on your knees'), findsOneWidget);
  });

  testWidgets('leaving halfway signs out, and nothing is lost', (
    tester,
  ) async {
    final app = await Journey.begin(tester);
    await claim(app, 'alexmoves');
    await app.goBack();
    app.sees('Nothing is lost. Sign in again and carry on from here.');
    await app.press('Sign out');
    app.sees('Continue with Google');
    await app.press('Continue with Google');
    app.sees('1 of 3');
  });

  testWidgets('no signal the very first time can be tried again', (
    tester,
  ) async {
    final app = await Journey.begin(tester, isSignedIn: false);
    app.server.isReachable = false;
    await app.press('Continue with Google');
    app.sees('Almost there');
    app.server.isReachable = true;
    await app.press('Try again');
    app.sees('Pick a username');
  });

  testWidgets('training that cannot be fetched is not shown as empty', (
    tester,
  ) async {
    final app = await Journey.begin(
      tester,
      training: Demo.workout(todays: Demo.partOfToday),
      isSignedIn: false,
    );
    app.server.failing.add('GET /v1/workout-snapshot');
    await app.press('Continue with Google');
    app.sees('Your training didn’t load');
    app.server.failing.clear();
    await app.press('Try again');
    app.sees('32');
  });
}
