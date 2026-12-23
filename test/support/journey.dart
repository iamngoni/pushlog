//
//  pushlog
//  journey.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:dartz/dartz.dart' show Right;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pushlog/app.dart';
import 'package:pushlog/core/services/app_info_service.dart';
import 'package:pushlog/core/views/widgets/ledger_row.dart';
import 'package:pushlog/core/views/widgets/pushlog_switch.dart';
import 'package:pushlog/live/models/face_tracking_snapshot.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'demo.dart';
import 'fake_account.dart';
import 'fake_camera.dart';
import 'fake_phone.dart';
import 'fake_server.dart';
import 'fake_watch.dart';
import 'fake_world.dart';
import 'mocks.dart';
import 'page_tester.dart';

/// Someone using the whole app on a made-up phone.
///
/// Everything in `lib` is the real thing. What is pretended is what lies
/// outside it: the server, the accounts, the camera, the watch and the phone.
class Journey {
  Journey._(this.tester, this.world);

  /// Opens the app for someone who has [training] behind them. Without any
  /// they have only just signed in, and with [isSignedIn] false not even
  /// that.
  static Future<Journey> begin(
    WidgetTester tester, {
    WorkoutLoaded? training,
    bool isSignedIn = true,
    void Function(FakeServer server)? prepare,
  }) async {
    final journey = Journey._(
      tester,
      FakeWorld(training: training, isSignedIn: isSignedIn),
    );
    prepare?.call(journey.server);
    SharedPreferences.setMockInitialValues(const {});
    tester.takePhone();
    await journey.open();
    return journey;
  }

  final WidgetTester tester;
  final FakeWorld world;

  final FakeCamera camera = FakeCamera();
  final FakeWatch watch = FakeWatch();
  final FakePhone phone = FakePhone();
  final FakeHealth health = FakeHealth();
  final FakeReminders reminders = FakeReminders();
  final FakeAlerts alerts = FakeAlerts();

  FakeServer get server => world.server;
  FakeAccount get account => world.account;

  /// Starts the app, with whatever this phone still has stored on it. Closes
  /// it first if it is open.
  Future<void> open() async {
    await tester.pumpWidget(const SizedBox());
    final info = MockAppInfo();
    when(info.load).thenAnswer(
      (_) async => const Right(AppInfo(version: '1.3.0', buildNumber: '28')),
    );
    await world.register(
      info: info,
      reminders: reminders,
      alerts: alerts,
      health: health,
      camera: camera,
      watch: watch,
      phone: phone,
    );
    await tester.pumpWidget(App(key: UniqueKey()));
    await tester.rest();
  }

  Future<void> press(String words) => tester.tapWords(words);

  /// For a button that is drawn as an icon and only named out loud.
  Future<void> pressIcon(String name) async {
    final button = find.bySemanticsLabel(name).last;
    if (button.hitTestable().evaluate().isEmpty) {
      await tester.ensureVisible(button);
      await tester.rest();
    }
    await tester.tap(button);
    await tester.rest();
  }

  /// Moves the switch on the row with this [name].
  Future<void> flip(String name) async {
    final toggle = find.descendant(
      of: find.ancestor(of: find.text(name), matching: find.byType(LedgerRow)),
      matching: find.byType(PushlogSwitch),
    );
    await tester.ensureVisible(toggle);
    await tester.rest();
    await tester.tap(toggle);
    await tester.rest();
  }

  /// Messages stand over the top of the page for a few seconds.
  Future<void> waitOutNotice() async {
    await tester.pump(const Duration(seconds: 8));
    await tester.rest();
  }

  Future<void> goBack() => pressIcon('Back');

  /// The phone's own way back: a swipe from the edge, or Android's button.
  Future<void> swipeBack() async {
    await tester.binding.handlePopRoute();
    await tester.rest();
  }

  /// Words that can be read on the screen now.
  void sees(String words) => expect(find.text(words), findsAtLeast(1));

  void doesNotSee(String words) => expect(find.text(words), findsNothing);

  /// Someone's settings and plan, as the server has them.
  WorkoutPreferences get settings => server.snapshot!.preferences;

  /// What the server has for today.
  List<WorkoutSession> get setsToday => [
    for (final session in server.snapshot?.sessions ?? const <WorkoutSession>[])
      if (session.date.isAfter(Demo.today)) session,
  ]..sort((a, b) => a.date.compareTo(b.date));

  int get repsToday => setsToday.fold(0, (sum, set) => sum + set.reps);

  /// Gets into place over the phone and stays there until the counting
  /// starts. That takes as long as it does in life.
  Future<void> holdStill() async {
    for (var frame = 0; frame < 30; frame++) {
      if (find.text('End set').evaluate().isNotEmpty) break;
      camera.see(
        const FaceTrackingSnapshot(
          phase: FaceTrackingPhase.ready,
          closeness: 1,
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 150)),
      );
      await tester.pump(const Duration(milliseconds: 150));
    }
    await tester.rest();
  }
}
