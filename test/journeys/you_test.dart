//
//  pushlog
//  you_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushlog/auth/models/user_profile.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/core/views/widgets/pushlog_page.dart';
import 'package:pushlog/injection.dart';
import 'package:pushlog/platform/health/health_service.dart';
import 'package:pushlog/settings/services/data_export.dart';
import 'package:pushlog/weight/models/data/weight_settings.dart';
import 'package:pushlog/weight/models/repos/abs/weight_repository.dart';
import 'package:pushlog/workout/models/repos/abs/workout_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/demo.dart';
import '../support/fake_server.dart';
import '../support/fonts.dart';
import '../support/journey.dart';
import '../support/page_tester.dart';

void main() {
  setUpAll(loadFonts);

  final today = dayKeyOf(Demo.today);

  Future<Journey> openYou(
    WidgetTester tester, {
    void Function(FakeServer server)? prepare,
  }) async {
    final app = await Journey.begin(
      tester,
      training: Demo.workout(todays: Demo.partOfToday),
      prepare: prepare,
    );
    await app.press('You');
    return app;
  }

  testWidgets('an alert is only on when the phone will deliver it', (
    tester,
  ) async {
    final app = await openYou(tester);
    await app.flip('Before a run of days ends');
    expect(app.settings.streakRemindersEnabled, isFalse);

    app.reminders.allows = false;
    await app.flip('Before a run of days ends');
    app.sees('Notifications are off for Pushlog');
    expect(app.settings.streakRemindersEnabled, isFalse);
    await app.press('Open settings');
    expect(app.phone.timesSettingsOpened, 1);

    app.reminders.allows = true;
    await app.flip('Before a run of days ends');
    await app.flip('After a few days away');
    await app.flip('When the lead changes');
    await app.flip('Remind me');
    expect(app.settings.streakRemindersEnabled, isTrue);
    expect(app.settings.comebackRemindersEnabled, isFalse);
    expect(app.settings.competitionNotificationsEnabled, isFalse);
    expect(app.settings.remindersEnabled, isFalse);
    expect(app.reminders.following, isNull);
    // The rest of what someone chose is still as it was.
    expect(
      app.settings.trainingPlan!.toJson(),
      Demo.workout().preferences.trainingPlan!.toJson(),
    );
  });

  testWidgets('sharing weight from here never shares the number', (
    tester,
  ) async {
    final app = await openYou(tester);
    app.sees('Never the number itself');
    await app.flip('Share my weight change');
    expect(
      app.server.weightSettings,
      const WeightSettings(shareProgress: true),
    );
    await app.flip('Share my weight change');
    expect(app.server.weightSettings, const WeightSettings());
  });

  testWidgets('health is off until it is allowed', (tester) async {
    final app = await openYou(tester);
    await app.flip('Health Connect');
    expect(app.settings.healthSyncEnabled, isFalse);
    app.health.allows = false;
    await app.flip('Health Connect');
    app.sees('Pushlog can’t write to Health Connect yet');
    expect(app.settings.healthSyncEnabled, isFalse);
    app.health.allows = true;
    await app.waitOutNotice();
    await app.flip('Health Connect');
    expect(app.settings.healthSyncEnabled, isTrue);
  });

  testWidgets('health switched on elsewhere still has to be allowed here', (
    tester,
  ) async {
    final app = await openYou(tester);
    expect(app.settings.healthSyncEnabled, isTrue);
    app.sees('Saves each set, with heart rate and calories');

    app.health.status = HealthAuthorizationStatus.notDetermined;
    await app.open();
    await app.press('You');
    app.sees('Not allowed yet. Let Pushlog write workouts in Health Connect.');
    await app.flip('Health Connect');
    expect(app.health.status, HealthAuthorizationStatus.authorized);
    app.sees('Saves each set, with heart rate and calories');
    expect(app.settings.healthSyncEnabled, isTrue);
  });

  testWidgets('a watch that is switched off is left alone', (tester) async {
    final app = await openYou(tester);
    app.sees('Joins in whenever you count');
    await app.flip('Wear OS watch');
    expect(app.settings.watchEnabled, isFalse);
  });

  testWidgets('a new username, once it is free', (tester) async {
    final app = await openYou(
      tester,
      prepare: (server) => server.people.add(
        const UserProfile(uid: 'maya', username: 'maya', usernameLower: 'maya'),
      ),
    );
    app.sees('@alexmoves');
    await app.press('Edit');
    await tester.enterText(find.byType(TextField), 'maya');
    await tester.rest();
    await app.press('Use @maya');
    app.sees('That username is taken.');
    await tester.enterText(find.byType(TextField), 'alex moves!');
    await tester.rest();
    // Spaces and marks cannot be typed at all.
    app.doesNotSee('Use @alex moves!');
    await tester.enterText(find.byType(TextField), 'alex_lifts');
    await tester.rest();
    await app.press('Use @alex_lifts');
    app
      ..sees('@alex_lifts')
      ..doesNotSee('Change your username');
    expect(app.server.me.username, 'alex_lifts');
  });

  testWidgets('dark stays dark the next time', (tester) async {
    final app = await openYou(tester);
    Color shown() => AppTheme.of(
      tester.element(find.byType(PushlogPage).first),
    ).background;
    expect(shown(), AppTheme.light.background);
    await app.press('Light or dark');
    await app.press('Dark');
    expect(shown(), AppTheme.dark.background);
    await app.open();
    expect(shown(), AppTheme.dark.background);
  });

  testWidgets('a copy has every set and every weigh-in', (tester) async {
    final app = await openYou(
      tester,
      prepare: (server) => server.weighIns[today] = 80400,
    );
    final text = await DataExport(
      workouts: getIt<WorkoutRepository>(),
      weights: getIt<WeightRepository>(),
    ).contents();
    final copy = jsonDecode(text!) as Map<String, dynamic>;
    final sets = copy['sessions'] as List;
    expect(sets, hasLength(app.server.snapshot!.sessions.length));
    expect(text, contains('80400'));
  });

  testWidgets('clearing takes everything but the account', (tester) async {
    final app = await openYou(
      tester,
      prepare: (server) => server.weighIns[today] = 80400,
    );
    await app.press('Clear history and start over');
    app.sees('Clear everything?');
    await app.press('Cancel');
    expect(app.repsToday, 32);

    await app.press('Clear history and start over');
    await app.press('Clear everything');
    app.sees('How many push-ups can you do in a row?');
    final left = app.server.snapshot!;
    expect(left.sessions, isEmpty);
    expect(left.dayTotals, isEmpty);
    expect(left.preferences.trainingPlan, isNull);
    expect(left.historyClearedAt, isNotNull);
    expect(app.server.weighIns, isEmpty);
    expect(app.server.me.username, 'alexmoves');
  });

  testWidgets('signing out and back in picks up where it was', (tester) async {
    final app = await openYou(tester);
    await app.press('Sign out');
    app.sees('Sign out?');
    await app.press('Sign out');
    app.sees('Continue with Google');
    expect(app.account.currentUser, isNull);
    expect(app.watch.isForgotten, isTrue);
    expect(app.reminders.following, isNull);
    expect(app.alerts.isOn, isFalse);
    expect(app.repsToday, 32);

    await app.press('Continue with Google');
    app.sees('32');
  });

  testWidgets('deleting the account leaves nothing behind', (tester) async {
    final app = await openYou(
      tester,
      prepare: (server) => server.weighIns[today] = 80400,
    );
    await app.press('Delete my account');
    app.sees('Delete your account?');
    await app.press('Delete my account');
    app.sees('Continue with Google');
    expect(app.server.isDeleted, isTrue);
    expect(app.account.person.isDeleted, isTrue);
    expect(app.account.person.timesConfirmed, 1);
    expect(app.watch.isForgotten, isTrue);

    final phone = await SharedPreferences.getInstance();
    final kept = [
      for (final key in phone.getKeys()) '$key ${phone.get(key)}',
    ].where((line) => line.contains(Demo.me.uid));
    expect(kept, isEmpty);
  });

  testWidgets('thinking better of it at the last step deletes nothing', (
    tester,
  ) async {
    final app = await openYou(tester);
    app.account.person.refusesToConfirm = true;
    await app.press('Delete my account');
    await app.press('Delete my account');
    app
      ..sees('@alexmoves')
      ..doesNotSee('Your account wasn’t deleted');
    expect(app.server.isDeleted, isFalse);
    expect(app.account.person.isDeleted, isFalse);
    expect(app.repsToday, 32);
  });

  testWidgets('an account that could not be deleted says so', (tester) async {
    final app = await openYou(tester);
    app.server.isReachable = false;
    await app.press('Delete my account');
    await app.press('Delete my account');
    app
      ..sees('Your account wasn’t deleted')
      ..sees('@alexmoves');
    expect(app.account.person.isDeleted, isFalse);
  });

  testWidgets('says when the backup did not work', (tester) async {
    final app = await openYou(tester);
    app.sees('Backed up');
    app.server.isReachable = false;
    await app.press('Back up now');
    app
      ..sees('Not backed up')
      ..sees('Your reps are safe on this phone. Check your connection.');
    app.server.isReachable = true;
    await app.press('Back up now');
    app
      ..sees('Backed up')
      ..sees('Just now');
  });

  testWidgets('does not suggest trying again when that will not help', (
    tester,
  ) async {
    final app = await openYou(tester);
    app.server.mostSets = 10;
    await app.press('Back up now');
    app
      ..sees('Not backed up')
      ..sees(
        'Your history is too long to back up. '
        'All of it is on this phone, and you can export a copy.',
      );
  });
}
