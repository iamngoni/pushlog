//
//  pushlog
//  two_phones_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/24.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:convert';

import 'package:glados/glados.dart';
import 'package:pushlog/training/models/best_test.dart';
import 'package:pushlog/training/models/plan_draft.dart';
import 'package:pushlog/training/models/training_plan.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';
import 'package:pushlog/workout/models/data/workout_snapshot.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

import '../support/fake_snapshot_store.dart';
import '../support/training_phone.dart';

/// Two phones that belong to the same person, each with the whole app's
/// training on it, and one server between them.
void main() {
  late Map<String, FakeSnapshotStore> server;
  late TrainingPhone phone;
  late TrainingPhone tablet;

  Future<void> start() async {
    server = {};
    phone = TrainingPhone(server);
    tablet = TrainingPhone(server);
    await phone.open();
    await tablet.open();
  }

  setUp(start);

  final plan = const PlanDraft(fullBest: 20).toPlan(DateTime.now());

  /// Someone who has made a plan, on both phones.
  Future<void> startWithPlan() async {
    await start();
    await phone.choose(
      (settings) => settings.copyWith(trainingPlan: () => plan),
    );
    await tablet.backUp();
  }

  WorkoutSnapshot onServer([String uid = 'alex']) =>
      server[uid]?.snapshot ?? const WorkoutSnapshot();

  Map<String, int> repsIn(WorkoutSnapshot snapshot) => {
    for (final set in snapshot.sessions) set.id: set.reps,
  };

  Set<String> idsIn(WorkoutSnapshot snapshot) => repsIn(snapshot).keys.toSet();

  test('a set logged on one is on the other after its next save', () async {
    await phone.count('phone');
    await tablet.count('tablet');
    await phone.backUp();

    expect(phone.sets, {'phone', 'tablet'});
    expect(tablet.sets, {'phone', 'tablet'});
    expect(idsIn(onServer()), {'phone', 'tablet'});
  });

  test('one left open does not undo what was done on the other', () async {
    await phone.count('first');
    await tablet.backUp();
    await tablet.count('second');
    await tablet.press(const DeleteSessionEvent('first'));

    await phone.count('third');

    expect(phone.sets, {'second', 'third'});
    expect(idsIn(onServer()), {'second', 'third'});
    expect(idsIn(await phone.onDisk()), {'second', 'third'});
  });

  test('nor after a start that could only read', () async {
    await phone.count('first');
    await tablet.count('second');
    phone.canUpload = false;
    await phone.open();
    phone.canUpload = true;

    await phone.count('third');

    expect(phone.sets, {'first', 'second', 'third'});
    expect(idsIn(onServer()), {'first', 'second', 'third'});
  });

  test('what was deleted elsewhere goes, even with nothing new', () async {
    await phone.count('first');
    await phone.count('second');
    await tablet.backUp();
    phone.hasSignal = false;
    await phone.open();
    await tablet.press(const DeleteSessionEvent('first'));
    phone.hasSignal = true;

    await phone.backUp();
    expect(phone.sets, {'second'});

    await phone.count('third');
    expect(phone.sets, {'second', 'third'});
    expect(idsIn(onServer()), {'second', 'third'});
  });

  test('a history cleared elsewhere stays cleared', () async {
    await phone.count('first');
    await tablet.backUp();
    phone.hasSignal = false;
    await phone.open();
    await tablet.press(const ResetWorkoutDataEvent());
    phone.hasSignal = true;

    await phone.count('after');
    expect(phone.sets, {'after'});
    await phone.count('later');
    expect(idsIn(onServer()), {'after', 'later'});
  });

  test('a set is kept when only the one before it was backed up', () async {
    await phone.count('first');
    await tablet.count('elsewhere');
    phone.hasSignal = false;
    await phone.open();
    phone
      ..hasSignal = true
      ..slowDown();
    await phone.count('one');
    phone.loseSignalAfterNextUpload();
    await phone.count('two');
    await phone.letThrough();
    expect(idsIn(await phone.onDisk()), containsAll(<String>{'one', 'two'}));

    phone.canUpload = true;
    await phone.open();

    const all = {'first', 'elsewhere', 'one', 'two'};
    expect(phone.sets, all);
    expect(idsIn(onServer()), all);
  });

  test('a new best is not undone by a set saved on the other', () async {
    await startWithPlan();
    final tested = plan.withTest(BestTest(date: DateTime.now(), reps: 31));
    await tablet.choose(
      (settings) => settings.copyWith(trainingPlan: () => tested),
    );

    // The phone still shows the plan from before the test.
    await phone.count('set');
    await tablet.open();

    expect(phone.settings.trainingPlan, tested);
    expect(tablet.settings.trainingPlan, tested);
  });

  test('nor by another setting changed there', () async {
    await startWithPlan();
    final tested = plan.withTest(BestTest(date: DateTime.now(), reps: 31));
    await tablet.choose(
      (settings) => settings.copyWith(trainingPlan: () => tested),
    );

    await phone.choose((settings) => settings.copyWith(reminderHour: 6));
    await tablet.open();

    for (final each in [phone, tablet]) {
      expect(each.settings.trainingPlan, tested);
      expect(each.settings.reminderHour, 6);
    }
  });

  group('with a plan on this phone', () {
    setUp(startWithPlan);

    test('it can be used while the signal is still slow', () async {
      await phone.count('before');
      await tablet.count('elsewhere');

      await phone.open(isSlow: true);
      expect(phone.sets, {'before'});
      expect(phone.screen.isSyncing, isTrue);
      await phone.count('straight away');
      expect(phone.sets, {'before', 'straight away'});

      await phone.letThrough();
      const all = {'before', 'elsewhere', 'straight away'};
      expect(phone.sets, all);
      expect(idsIn(onServer()), all);
      expect(phone.screen.isSyncing, isFalse);
    });

    test('and without any', () async {
      await phone.count('before');
      phone.hasSignal = false;

      await phone.open();

      expect(phone.sets, {'before'});
      expect(phone.settings.trainingPlan, plan);
      expect(phone.screen.isSyncing, isFalse);
      expect(phone.screen.syncError, isNull);
    });

    test('clearing it does not wait for signal either', () async {
      await phone.count('before');
      phone.slowDown();
      await phone.count('on its way');

      await phone.press(const ResetWorkoutDataEvent());
      expect(phone.sets, isEmpty);
      expect(phone.settings.trainingPlan, isNull);

      await phone.letThrough();
      await tablet.backUp();
      for (final each in [phone, tablet]) {
        expect(each.sets, isEmpty);
        expect(each.settings.trainingPlan, isNull);
      }
      expect(onServer().sessions, isEmpty);
    });
  });

  test('without one here, it looks for one before asking for it', () async {
    await startWithPlan();
    final other = TrainingPhone(server);

    await other.open(isSlow: true);
    expect(other.app.state, const WorkoutLoading());

    await other.letThrough();
    expect(other.settings.trainingPlan, plan);
  });

  // Before 1.3.0 nobody noted when a setting was changed or a count put
  // right. The phone that saved last is the best guess there is, except for
  // what never left the other one.
  group('next to an app from before 1.3.0', () {
    final retested = const PlanDraft(fullBest: 33).toPlan(DateTime.now());

    /// What such an app saves, with one set in it.
    WorkoutSnapshot older(
      DateTime at, {
      int reps = 20,
      TrainingPlan? plan,
      bool isSent = true,
    }) => WorkoutSnapshot(
      sessions: [
        WorkoutSession(
          id: 'shared',
          date: DateTime(2026, 12, 1, 7),
          reps: reps,
          source: WorkoutSource.live,
        ),
      ],
      preferences: WorkoutPreferences(trainingPlan: plan),
      updatedAt: at,
      lastSyncedAt: isSent ? at : DateTime(2026, 12),
    ).normalized();

    void saveElsewhere(WorkoutSnapshot snapshot) =>
        server['alex']!.snapshot = snapshot;

    // Put right in a basement on the old version, and the phone updated
    // overnight.
    final unsent = older(
      DateTime(2026, 12, 21),
      reps: 15,
      plan: retested,
      isSent: false,
    );
    void updateWithUnsent() {
      phone.close();
      phone.disk['pushlog.snapshot.alex'] = jsonEncode(unsent.toJson());
    }

    void expectEverywhere(Set<String> sets) {
      for (final (kept, settings) in [
        (repsIn(onServer()), onServer().preferences),
        (
          {for (final set in phone.screen.sessions) set.id: set.reps},
          phone.settings,
        ),
      ]) {
        expect(kept.keys.toSet(), sets);
        expect(kept['shared'], 15);
        expect(settings.trainingPlan, retested);
      }
    }

    setUp(() async {
      server['alex'] = FakeSnapshotStore();
      saveElsewhere(older(DateTime(2026, 12, 20), plan: plan));
      await phone.open();
    });

    test('what it saved last is kept, on a phone just updated', () async {
      phone.close();
      phone.disk['pushlog.snapshot.alex'] = jsonEncode(
        older(DateTime(2026, 12), plan: plan).toJson(),
      );
      saveElsewhere(older(DateTime(2026, 12, 21), reps: 15, plan: retested));

      await phone.open();
      expectEverywhere({'shared'});
    });

    test('and by a set saved on a phone that has not seen it', () async {
      saveElsewhere(older(DateTime.now(), reps: 15, plan: retested));

      await phone.count('set');
      expectEverywhere({'shared', 'set'});
      await phone.count('another');
      expectEverywhere({'shared', 'set', 'another'});
    });

    test('and when that set had to wait for signal', () async {
      saveElsewhere(older(DateTime.now(), reps: 15, plan: retested));
      phone.hasSignal = false;
      await phone.count('set');
      phone.hasSignal = true;

      await phone.open();
      expectEverywhere({'shared', 'set'});
    });

    for (final (ending, train) in [
      (
        'opened again with signal',
        () async {
          phone.hasSignal = false;
          await phone.open();
          await phone.count('set');
          phone.hasSignal = true;
          await phone.open();
        },
      ),
      (
        'left open until there is signal',
        () async {
          phone.hasSignal = false;
          await phone.open();
          await phone.count('set');
          phone.hasSignal = true;
          await phone.backUp();
        },
      ),
      (
        'closed before it heard anything',
        () async {
          await phone.open(isSlow: true);
          await phone.count('set');
          await phone.open();
        },
      ),
    ]) {
      for (final (meanwhile, savedElsewhereAt) in [
        ('', DateTime(2026, 12, 20)),
        (' after the other had saved', DateTime.now()),
      ]) {
        test('and what it never got to send, $ending$meanwhile', () async {
          updateWithUnsent();
          saveElsewhere(older(savedElsewhereAt, plan: plan));

          await train();
          expectEverywhere({'shared', 'set'});
        });
      }
    }

    test('and what it only sends once the other has saved', () async {
      await phone.count('set');
      // It has both copies by then, and says how recent the later one was.
      final both = onServer();
      saveElsewhere(
        both.copyWith(
          sessions: [
            for (final set in both.sessions)
              set.id == 'shared' ? set.copyWith(reps: 15) : set,
          ],
          preferences: both.preferences.copyWith(trainingPlan: () => retested),
        ),
      );

      await phone.count('another');
      expectEverywhere({'shared', 'set', 'another'});
    });

    test('and nothing of that is left to send once it has gone up', () async {
      updateWithUnsent();
      phone.hasSignal = false;
      await phone.open();
      await phone.count('set');
      expect(phone.screen.updatedAt, unsent.updatedAt);
      expect((await phone.onDisk()).updatedAt, unsent.updatedAt);

      phone.hasSignal = true;
      await phone.backUp();
      expect(phone.screen.updatedAt, isNull);
      expect((await phone.onDisk()).updatedAt, isNull);
      expect(onServer().updatedAt!.isAfter(unsent.updatedAt!), isTrue);
    });

    test('while what was changed here is not undone by it', () async {
      await phone.choose(
        (settings) => settings.copyWith(trainingPlan: () => retested),
      );
      await phone.press(
        const UpdateSessionRepsEvent(sessionId: 'shared', reps: 15),
      );
      saveElsewhere(older(DateTime.now(), plan: plan));

      await phone.count('set');
      expectEverywhere({'shared', 'set'});
    });
  });

  test('reminders follow a change made on the other', () async {
    await phone.choose((settings) => settings.copyWith(remindersEnabled: true));
    await tablet.backUp();
    expect(tablet.reminders.following?.reminderHour, 19);

    await phone.choose((settings) => settings.copyWith(reminderHour: 6));
    await tablet.count('set');

    expect(tablet.reminders.following?.reminderHour, 6);
  });

  test('and are only set up again when there is something new', () async {
    final before = phone.reminders.timesSetUp;
    await phone.count('here');
    expect(phone.reminders.timesSetUp, before + 1);

    await tablet.count('elsewhere');
    await phone.backUp();
    expect(phone.reminders.timesSetUp, before + 3);
    await phone.backUp();
    expect(phone.reminders.timesSetUp, before + 4);
  });

  group('someone else signs in on the same phone', () {
    test('while two backups are still under way', () async {
      server['maya'] = FakeSnapshotStore();
      await phone.count('alex-1');
      phone.slowDown();
      await phone.count('alex-2');
      await phone.count('alex-3');

      await phone.signInAs('maya');
      await phone.letThrough();
      await phone.count('maya-1');

      expect(phone.sets, {'maya-1'});
      expect(idsIn(onServer('maya')), {'maya-1'});
      expect(idsIn(await phone.onDisk(uid: 'maya')), {'maya-1'});
      final export = await phone.repository.exportJson();
      expect(export.getOrElse(() => 'alex'), isNot(contains('alex')));

      // And what the first person did is still there for them.
      await phone.signInAs('alex');
      expect(phone.sets, {'alex-1', 'alex-2', 'alex-3'});
      expect(idsIn(onServer()), {'alex-1', 'alex-2', 'alex-3'});
    });

    test('and nothing is left where nobody would find it', () async {
      phone.slowDown();
      await phone.count('alex-1');
      phone.account.currentUser = null;
      await phone.letThrough();

      expect(phone.disk.keys, ['pushlog.snapshot.alex']);
    });
  });

  // Whatever two phones do, in whatever order, with signal that comes, goes,
  // stalls and drops answers, and apps that are closed half way through.
  Glados(
    any.listWithLengthInRange(
      1,
      40,
      any.combine3(
        any.choose([true, false]),
        any.intInRange(0, 16),
        any.intInRange(0, 40),
        (isTablet, what, which) =>
            (isTablet: isTablet, what: what, which: which),
      ),
    ),
    ExploreConfig(numRuns: 300),
  ).test('two phones always end up with everything, once', (moves) async {
    await startWithPlan();
    final phones = [phone, tablet];
    // What there should be: reps by set, and what was chosen.
    final reps = <String, int>{};
    var chosen = const WorkoutPreferences().copyWith(trainingPlan: () => plan);
    final loggedOn = {phone: <String>{}, tablet: <String>{}};

    for (final (index, move) in moves.indexed) {
      final here = move.isTablet ? tablet : phone;
      final sets = here.screen.sessions;
      final set = sets.isEmpty ? null : sets[move.which % sets.length];
      final wasOnServer = idsIn(onServer());
      switch (move.what) {
        case 0 || 1 || 2:
          final id = 'set-$index';
          reps[id] = move.which + 1;
          loggedOn[here]!.add(id);
          await here.count(id, reps: move.which + 1);
        case 3 when set != null:
          reps.remove(set.id);
          await here.press(DeleteSessionEvent(set.id));
        case 4 when set != null:
          final right = move.which + 1;
          // One that was deleted on the other phone stays deleted.
          if (set.reps != right && reps.containsKey(set.id)) {
            reps[set.id] = right;
          }
          await here.press(
            UpdateSessionRepsEvent(sessionId: set.id, reps: right),
          );
        case 5:
          final wanted = move.which % 24;
          if (here.settings.reminderHour != wanted) {
            chosen = chosen.copyWith(reminderHour: wanted);
          }
          await here.choose(
            (settings) => settings.copyWith(reminderHour: wanted),
          );
        case 14:
          final isOn = !here.settings.remindersEnabled;
          chosen = chosen.copyWith(remindersEnabled: isOn);
          await here.choose(
            (settings) => settings.copyWith(remindersEnabled: isOn),
          );
        case 15:
          final wanted = PlanDraft(
            fullBest: 21 + move.which,
          ).toPlan(DateTime(2026, 12));
          if (here.settings.trainingPlan != wanted) {
            chosen = chosen.copyWith(trainingPlan: () => wanted);
          }
          await here.choose(
            (settings) => settings.copyWith(trainingPlan: () => wanted),
          );
        case 6:
          here.hasSignal = !here.hasSignal;
        case 7:
          here.canUpload = !here.canUpload;
        case 8:
          here.slowDown();
        case 9:
          await here.letThrough();
        case 10:
          here.connection.losesNextAnswer = true;
        case 11:
          here.loseSignalAfterNextUpload();
        case 12:
          await here.open(isSlow: move.which.isOdd);
          // Without a plan here it waits to hear about one.
          if (here.app.state is WorkoutLoading) await here.letThrough();
        case 13 when move.which < 10:
          reps.clear();
          chosen = const WorkoutPreferences();
          await here.press(const ResetWorkoutDataEvent());
      }

      final onServerNow = idsIn(onServer());
      expect(
        onServerNow,
        containsAll(wasOnServer.where(reps.containsKey)),
        reason: 'nobody writes over what the other phone stored',
      );
      for (final each in phones) {
        final onDisk = idsIn(await each.onDisk());
        expect(
          onDisk,
          containsAll(loggedOn[each]!.intersection(each.sets)),
          reason: 'closing the app now loses nothing done on this phone',
        );
        expect(
          {...onDisk, ...onServerNow},
          containsAll(each.sets),
          reason: 'everything on screen is kept somewhere',
        );
        expect(
          each.screen.totalAllTime,
          each.screen.sessions.fold<int>(0, (total, set) => total + set.reps),
        );
      }
    }

    for (final each in phones) {
      each
        ..hasSignal = true
        ..canUpload = true
        ..connection.beforeStoring = null
        ..connection.losesNextAnswer = false;
      await each.letThrough();
    }
    for (final each in [phone, tablet, phone]) {
      await each.backUp();
    }

    for (final kept in [
      onServer(),
      for (final each in phones) ...[
        await each.onDisk(),
        WorkoutSnapshot(
          sessions: each.screen.sessions,
          preferences: each.settings,
        ),
      ],
    ]) {
      expect(repsIn(kept), reps);
      expect(kept.preferences.copyWith(changedAt: const {}), chosen);
    }
  });
}
