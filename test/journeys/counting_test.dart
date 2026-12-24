//
//  pushlog
//  counting_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/live/models/face_tracking_snapshot.dart';
import 'package:pushlog/platform/watch/watch_state.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';

import '../support/demo.dart';
import '../support/fonts.dart';
import '../support/journey.dart';
import '../support/page_tester.dart';

void main() {
  setUpAll(loadFonts);

  Future<Journey> begin(WidgetTester tester) => Journey.begin(
    tester,
    training: Demo.workout(todays: Demo.partOfToday),
  );

  /// Counts a set by tapping the screen.
  Future<void> tapReps(Journey app, int reps) async {
    for (var rep = 0; rep < reps; rep++) {
      await app.tester.tapAt(const Offset(200, 300));
      await app.tester.pump(const Duration(milliseconds: 40));
    }
    await app.tester.rest();
  }

  testWidgets('a set by camera goes from the floor into the log', (
    tester,
  ) async {
    final app = await begin(tester);
    app.watch.keeper = HealthKitWriteOwner.phone;

    await app.press('Count set 3');
    app
      ..sees('Set 3, 10 reps to go')
      ..sees('Lean over the phone')
      ..sees('The camera picture never leaves this phone');
    expect(app.phone.isKeptAwake, isTrue);

    await app.holdStill();
    app.sees('End set');
    for (final depth in [92, 90, 88, 86, 84, 82, 80, 78, 76, 74]) {
      app.camera.doRep(depth: depth);
      await tester.pump(const Duration(milliseconds: 100));
    }
    app.sees('That’s the set. Extra reps count too.');
    expect(app.watch.repsShown, 10);
    app.watch.measure(heartRate: 131, calories: 5);
    await tester.rest();

    await app.press('End set');
    app
      ..sees('Set 3, counted by camera')
      ..sees('Deepest 92%')
      ..sees('Last rep 74%')
      ..sees('131')
      ..sees('42 of 42, done');
    expect(app.repsToday, 32);
    expect(app.camera.isOpen, isFalse);

    await app.press('Save 10 reps');
    app.sees('Done for today');
    expect(app.phone.isKeptAwake, isFalse);
    final set = app.setsToday.last;
    expect(set.reps, 10);
    expect(set.source, WorkoutSource.live);
    expect(set.latestHeartRate, 131);
    expect(
      [for (final mark in set.repMarks) mark.depth],
      [92, 90, 88, 86, 84, 82, 80, 78, 76, 74],
    );
    expect(app.health.workouts, {set.id: 10});
  });

  testWidgets('without the camera every tap is a rep', (tester) async {
    final app = await begin(tester);
    app.camera.opensAs = FaceTrackingPhase.permissionDenied;
    await app.press('Count set 3');
    app.sees('The camera is switched off');
    await app.press('Open settings');
    expect(app.phone.timesSettingsOpened, 1);

    await app.press('Count by hand');
    app.sees('Tap anywhere for each rep');
    await tapReps(app, 6);

    await app.press('Pause');
    app.sees('Paused');
    await tapReps(app, 3);
    await app.press('Resume');
    await tapReps(app, 2);

    await app.press('End set');
    app
      ..sees('Set 3, counted by hand')
      ..sees('Depth isn’t measured by hand');
    await app.pressIcon('One fewer');
    await app.pressIcon('One fewer');
    await app.pressIcon('One more');
    await app.press('Save 7 reps');
    app.sees('3 to go in set 3');
    final set = app.setsToday.last;
    expect(set.reps, 7);
    expect(set.repMarks, everyElement(RepMark.byHand));
  });

  testWidgets('leaving asks first, and only when there is something to lose', (
    tester,
  ) async {
    final app = await begin(tester);
    await app.press('Count set 3');
    await app.pressIcon('Close');
    app.sees('Count set 3');

    await app.press('Count set 3');
    await app.press('Count by hand');
    await tapReps(app, 3);
    await app.swipeBack();
    app
      ..sees('Discard 3 reps?')
      ..sees('Paused');
    await app.press('Keep going');
    await app.press('Resume');
    await tapReps(app, 1);
    await app.press('End set');
    await app.press('Discard');
    app.sees('Discard 4 reps?');
    await app.press('Discard');
    app.sees('Count set 3');
    expect(app.repsToday, 32);
    expect(app.watch.dropped, hasLength(1));
    expect(app.health.workouts, isEmpty);
  });

  testWidgets('ending without a rep saves nothing and asks nothing', (
    tester,
  ) async {
    final app = await begin(tester);
    await app.press('Count set 3');
    await app.press('Count by hand');
    await app.press('End set');
    app.sees('Count set 3');
    expect(app.repsToday, 32);
  });

  testWidgets('the watch can add, stop and save', (tester) async {
    final app = await begin(tester);
    await app.press('Count set 3');
    await app.press('Count by hand');
    await tapReps(app, 5);
    app.watch.press('addReps', value: 2);
    await tester.rest();
    expect(app.watch.repsShown, 7);

    app.watch.press('end');
    await tester.rest();
    app.sees('Save 7 reps');

    // Half way to throwing it away on the phone, Done is pressed on the
    // watch.
    await app.press('Discard');
    app.sees('Discard 7 reps?');
    app.watch.press('save');
    await tester.rest();
    app
      ..sees('3 to go in set 3')
      ..doesNotSee('Discard 7 reps?');
    expect(app.repsToday, 39);
  });

  testWidgets('a set stops when another app comes to the front', (
    tester,
  ) async {
    final app = await begin(tester);
    await app.press('Count set 3');
    await app.press('Count by hand');
    await tapReps(app, 2);
    const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.rest();
    app.sees('Paused');
  });

  testWidgets('a test moves the plan', (tester) async {
    // Week four of twelve, when the plan asks for a new best.
    final app = await Journey.begin(
      tester,
      training: Demo.workout(
        plan: Demo.plan(start: addDays(mondayOf(Demo.today), -21)),
      ),
    );
    await app.press('Test your best');
    app.sees('Test your best');
    await app.press('Count by hand');
    await tapReps(app, 31);
    await app.press('That’s my best');
    app
      ..sees('Your best in a row')
      ..sees('Plan from next week');
    await app.press('Save 31 reps');

    final plan = app.server.snapshot!.preferences.trainingPlan!;
    expect(plan.tests.last.reps, 31);
    expect(isSameDay(plan.tests.last.date, DateTime.now()), isTrue);
    expect(app.repsToday, 31);
  });

  testWidgets('a set the health app turns away is still in the log', (
    tester,
  ) async {
    final app = await begin(tester);
    await app.health.requestAuthorization();
    app.health.allows = false;
    await app.health.requestAuthorization();
    await app.press('Count set 3');
    await app.press('Count by hand');
    await tapReps(app, 5);
    await app.press('End set');
    await app.press('Save 5 reps');
    app
      ..sees('Saved, but not to Health Connect')
      ..sees('5 to go in set 3');
    expect(app.setsToday.last.isInHealth, isFalse);
  });
}
