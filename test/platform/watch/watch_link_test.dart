//
//  pushlog
//  watch_link_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:mocktail/mocktail.dart' hide any;
import 'package:pushlog/core/services/reminder_service.dart';
import 'package:pushlog/platform/watch/watch_entry.dart';
import 'package:pushlog/platform/watch/watch_link.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

import '../../support/fake_watch.dart';
import '../../support/memory_workout_repository.dart';

class _QuietReminders extends Fake implements ReminderService {
  @override
  Future<void> syncPreferences(
    Object? preferences, {
    Map<String, int> dayTotals = const {},
  }) async {}
}

void main() {
  late FakeWatch watch;
  late MemoryWorkoutRepository repository;
  late WorkoutBloc workout;
  late WatchLink link;

  Future<void> openApp() async {
    workout = WorkoutBloc(
      repository: repository,
      reminderService: _QuietReminders(),
    )..add(const LoadWorkoutDataEvent());
    link = WatchLink(watch: watch, workout: workout, owner: 'alex')..open();
    await pumpEventQueue();
  }

  Future<void> closeApp() async {
    await link.close();
    await workout.close();
  }

  WatchEntry entry(String id, int reps, {String? owner = 'alex'}) => WatchEntry(
    id: 'watch-$id',
    reps: reps,
    at: DateTime.now().millisecondsSinceEpoch,
    owner: owner,
  );

  int logged() => (workout.state as WorkoutLoaded).totalAllTime;

  Future<void> start() async {
    watch = FakeWatch();
    repository = MemoryWorkoutRepository();
    await openApp();
  }

  setUp(start);
  tearDown(closeApp);

  test(
    'shows today as soon as the log is open, and again when it changes',
    () async {
      expect(watch.shown.single.reps, 0);

      workout.add(const AddManualRepsEvent(10));
      await pumpEventQueue();
      expect(watch.shown.last.reps, 10);

      final sent = watch.shown.length;
      link.catchUp();
      await pumpEventQueue();
      expect(watch.shown, hasLength(sent), reason: 'nothing had changed');
    },
  );

  test('brings in reps from the watch and lets it forget them', () async {
    watch
      ..add(entry('a', 10))
      ..deliver();
    await pumpEventQueue();

    expect(logged(), 10);
    expect(watch.shown.last.kept, ['watch-a']);
    expect(watch.onWatch, isEmpty);
    expect(watch.onPhone, isEmpty);
  });

  test('finds what arrived while the app was closed', () async {
    await closeApp();
    watch
      ..add(entry('a', 10))
      ..deliver();
    await pumpEventQueue();
    expect(watch.onPhone, hasLength(1));

    await openApp();
    expect(logged(), 10);
    expect(watch.onPhone, isEmpty);
  });

  test("never counts someone else's reps", () async {
    watch
      ..add(entry('theirs', 50, owner: 'maya'))
      ..add(entry('unsigned', 3, owner: null))
      ..deliver();
    await pumpEventQueue();

    expect(logged(), 3);
    expect(watch.onPhone, isEmpty);
  });

  test(
    'a set deleted on the phone does not come back from the watch',
    () async {
      final mistake = entry('a', 50);
      watch
        ..add(mistake)
        ..deliver();
      await pumpEventQueue();
      workout.add(const DeleteSessionEvent('watch-a'));
      await pumpEventQueue();

      // An old message turns up late.
      watch
        ..add(mistake)
        ..deliver();
      await pumpEventQueue();

      expect(logged(), 0);
      expect(watch.onPhone, isEmpty);
    },
  );

  // Anything can happen between a wrist and a phone in a pocket: the app is
  // closed, the watch is out of range, the same reps are sent again.
  Glados(any.listWithLengthInRange(1, 30, any.intInRange(0, 6))).test(
    'every rep added on the watch is counted once, whatever happens',
    (moves) async {
      await closeApp();
      await start();
      var isOpen = true;
      var added = 0;
      for (final (index, move) in moves.indexed) {
        switch (move) {
          case 0 || 1:
            watch.add(entry('$index', index + 1));
            added += index + 1;
          case 2 || 3:
            watch.deliver();
          case 4 when isOpen:
            await closeApp();
            isOpen = false;
          case 4:
            await openApp();
            isOpen = true;
          case 5 when isOpen:
            workout.add(const AddManualRepsEvent(1));
            added++;
        }
        await pumpEventQueue(times: 4);
      }
      if (!isOpen) await openApp();
      watch.deliver();
      await pumpEventQueue();

      expect(logged(), added);
      expect(watch.shown.last.reps, added);
      expect(watch.onWatch, isEmpty);
      expect(watch.onPhone, isEmpty);
    },
  );
}
