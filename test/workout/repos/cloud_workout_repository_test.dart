import 'dart:async';

import 'package:dartz/dartz.dart' show Either;
import 'package:glados/glados.dart';
import 'package:pushlog/core/models/data/application_error.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';
import 'package:pushlog/workout/models/data/workout_snapshot.dart';
import 'package:pushlog/workout/models/repos/impl/cloud_workout_repository.dart';
import 'package:pushlog/workout/models/repos/impl/local_workout_repository.dart';

import '../../support/fake_account.dart';
import '../../support/fake_backup.dart';
import '../../support/memory_storage.dart';

void main() {
  late FakeAccount account;
  late LocalWorkoutRepository phone;
  late FakeBackup server;
  late CloudWorkoutRepository repository;

  WorkoutSession set(String id, {int reps = 10, int hour = 7}) =>
      WorkoutSession(
        id: id,
        date: DateTime(2026, 12, 23, hour),
        reps: reps,
        source: WorkoutSource.manual,
      );

  WorkoutSnapshot log(List<WorkoutSession> sessions) =>
      WorkoutSnapshot(sessions: sessions).normalized();

  Set<String> idsIn(WorkoutSnapshot? snapshot) => {
    for (final session in snapshot?.sessions ?? <WorkoutSession>[]) session.id,
  };

  WorkoutSnapshot snapshotOf(
    Either<ApplicationError, WorkoutSnapshot> result,
  ) => result.getOrElse(() => throw TestFailure('$result'));

  void start() {
    account = FakeAccount(person: FakePerson(uid: 'alex'));
    phone = LocalWorkoutRepository(
      storage: MemoryStorage({}),
      scopeResolver: () => account.currentUser?.uid ?? 'guest',
    );
    server = FakeBackup(signedIn: () => account.currentUser!.uid);
    repository = CloudWorkoutRepository(
      localRepository: phone,
      auth: account,
      api: server,
    );
  }

  setUp(start);

  test('a new server is filled from the phone', () async {
    await phone.saveSnapshot(
      const WorkoutSnapshot(dayTotals: {'2026-08-06': 24}),
    );

    final loaded = snapshotOf(await repository.loadSnapshot());

    expect(loaded.dayTotals, {'2026-08-06': 24});
    expect(loaded.lastSyncedAt, isNotNull);
    expect(server.store.snapshot?.dayTotals, {'2026-08-06': 24});
  });

  test('a new phone is filled from the server, and only reads it', () async {
    server.store.snapshot = log([set('elsewhere')]);

    final loaded = snapshotOf(await repository.loadSnapshot());
    expect(idsIn(loaded), {'elsewhere'});
    // The two are the same now, whenever the other phone saved it.
    expect(loaded.lastSyncedAt, isNotNull);
    expect(idsIn(await phone.loadSnapshot()), {'elsewhere'});
    expect(server.store.uploads, 0);
  });

  test('backing up with nothing here yet looks at what there is', () async {
    final nothing = snapshotOf(await repository.loadSnapshot());
    server.store.snapshot = log([set('elsewhere')]);

    final saved = snapshotOf(await repository.saveSnapshot(nothing));

    expect(idsIn(saved), {'elsewhere'});
    expect(idsIn(await phone.loadSnapshot()), {'elsewhere'});
    expect(server.store.uploads, 0);
  });

  // Versions before 1.3.0 take their settings from whoever saved last.
  test('what is saved says when that was, and looking does not', () async {
    final before = DateTime.now();
    await repository.saveSnapshot(log([set('here')]));
    final savedAt = server.store.snapshot!.updatedAt!;
    expect(savedAt.isBefore(before), isFalse);

    await repository.loadSnapshot();
    expect(server.store.uploads, 2);
    expect(server.store.snapshot!.updatedAt, savedAt);
  });

  test('starts without signal, and keeps what the server has', () async {
    await phone.saveSnapshot(log([set('here')]));
    server
      ..store.snapshot = log([set('elsewhere', hour: 6)])
      ..isReachable = false;

    final loaded = snapshotOf(await repository.loadSnapshot());
    expect(idsIn(loaded), {'here'});

    // Back in signal. The first backup must not write over the other phone.
    server.isReachable = true;
    final saved = await repository.saveSnapshot(
      loaded.copyWith(sessions: [...loaded.sessions, set('new', hour: 8)]),
    );
    expect(idsIn(snapshotOf(saved)), {'here', 'elsewhere', 'new'});
    expect(idsIn(server.store.snapshot), {'here', 'elsewhere', 'new'});
    expect(idsIn(await phone.loadSnapshot()), {'here', 'elsewhere', 'new'});
  });

  test('does not present an empty history when it cannot look', () async {
    server.isReachable = false;
    expect((await repository.loadSnapshot()).isLeft(), isTrue);
  });

  test('a set saved without signal is on the phone all the same', () async {
    await repository.loadSnapshot();
    server.isReachable = false;

    final result = await repository.saveSnapshot(log([set('offline')]));

    expect(result.isLeft(), isTrue);
    expect(idsIn(await phone.loadSnapshot()), {'offline'});
  });

  test('a slow backup does not write over a set logged since', () async {
    await repository.loadSnapshot();
    final slow = server.holding = Completer<void>();
    final first = repository.saveSnapshot(log([set('one')]));
    await pumpEventQueue();
    final second = repository.saveSnapshot(log([set('one'), set('two')]));
    await pumpEventQueue();
    expect(idsIn(await phone.loadSnapshot()), {'one', 'two'});

    slow.complete();
    await Future.wait([first, second]);

    expect(idsIn(await phone.loadSnapshot()), {'one', 'two'});
    expect(idsIn(server.store.snapshot), {'one', 'two'});
  });

  test('sets that queue up go out together', () async {
    await repository.loadSnapshot();
    final slow = server.holding = Completer<void>();
    final sets = [
      for (var hour = 6; hour < 12; hour++) set('$hour', hour: hour),
    ];
    final saves = [
      for (var count = 1; count <= sets.length; count++)
        repository.saveSnapshot(log(sets.sublist(0, count))),
    ];
    await pumpEventQueue();
    slow.complete();
    await Future.wait(saves);

    expect(idsIn(server.store.snapshot), idsIn(log(sets)));
    // Everything before the last save was in it.
    expect(server.store.uploads, 1);
  });

  group('when another phone has saved since', () {
    setUp(() async {
      await repository.loadSnapshot();
      await repository.saveSnapshot(log([set('mine')]));
    });

    test('a phone left open brings the two together', () async {
      server.store.snapshot = log([set('mine'), set('theirs', hour: 6)]);

      final saved = snapshotOf(
        await repository.saveSnapshot(log([set('mine'), set('next', hour: 8)])),
      );

      expect(idsIn(saved), {'mine', 'theirs', 'next'});
      expect(idsIn(server.store.snapshot), {'mine', 'theirs', 'next'});
      expect(idsIn(await phone.loadSnapshot()), {'mine', 'theirs', 'next'});
    });

    test('that holds when it gets in between looking and saving', () async {
      server
        ..store.snapshot = log([set('mine'), set('theirs', hour: 6)])
        ..beforeStoring = () {
          server
            ..beforeStoring = () {
              server.store.snapshot = log([
                set('mine'),
                set('theirs', hour: 6),
                set('theirs-too', hour: 5),
              ]);
            }
            ..store.snapshot = server.store.snapshot;
        };

      await repository.saveSnapshot(log([set('mine'), set('next', hour: 8)]));

      const all = {'mine', 'theirs', 'theirs-too', 'next'};
      expect(idsIn(server.store.snapshot), all);
      expect(idsIn(await phone.loadSnapshot()), all);
    });

    test('gives up for now when it never gets a turn', () async {
      void interrupt() => server
        ..store.snapshot = server.store.snapshot
        ..beforeStoring = interrupt;
      interrupt();

      final result = await repository.saveSnapshot(log([set('mine')]));

      expect(
        result.fold((error) => error.code, (_) => null),
        'snapshot_changed',
      );
      server.beforeStoring = null;
      expect(
        (await repository.saveSnapshot(log([set('mine')]))).isRight(),
        isTrue,
      );
    });

    // Saved while the first of these was still being brought together with
    // the other phone, so it knows nothing of what came from there.
    test('a set logged meanwhile does not undo it', () async {
      server.store.snapshot = log([set('mine'), set('theirs', hour: 6)]);
      final slow = server.holding = Completer<void>();
      final first = repository.saveSnapshot(
        log([set('mine'), set('one', hour: 8)]),
      );
      await pumpEventQueue();
      final second = repository.saveSnapshot(
        log([set('mine'), set('one', hour: 8), set('two', hour: 9)]),
      );
      slow.complete();
      await Future.wait([first, second]);

      const all = {'mine', 'theirs', 'one', 'two'};
      expect(idsIn(server.store.snapshot), all);
      expect(idsIn(await phone.loadSnapshot()), all);
    });
  });

  test('a backup nobody heard about is found the next time', () async {
    await repository.loadSnapshot();
    server.losesNextAnswer = true;
    final unheard = await repository.saveSnapshot(log([set('one')]));
    expect(unheard.isLeft(), isTrue);

    final saved = await repository.saveSnapshot(log([set('one'), set('two')]));

    expect(idsIn(snapshotOf(saved)), {'one', 'two'});
    expect(idsIn(server.store.snapshot), {'one', 'two'});
  });

  test('what is on this phone is there without asking anyone', () async {
    await phone.saveSnapshot(log([set('here')]));
    server
      ..store.snapshot = log([set('elsewhere')])
      ..isReachable = false;

    expect(idsIn(snapshotOf(await repository.loadFromPhone())), {'here'});
  });

  group('clearing the history', () {
    setUp(() async {
      await phone.saveSnapshot(log([set('here')]));
      server.store.snapshot = log([set('here')]);
      await repository.loadSnapshot();
    });

    test('is done here at once, and on the server when it can be', () async {
      server.isReachable = false;
      final cleared = snapshotOf(await repository.resetSnapshot());
      expect(cleared.sessions, isEmpty);
      expect((await phone.loadSnapshot()).sessions, isEmpty);
      expect((await repository.saveSnapshot(cleared)).isLeft(), isTrue);

      server.isReachable = true;
      // The app is opened again, still knowing that it was cleared.
      final reopened = snapshotOf(await repository.loadSnapshot());
      expect(reopened.sessions, isEmpty);
      expect(server.store.snapshot?.sessions, isEmpty);
    });

    test('is not undone by a backup still under way', () async {
      final slow = server.holding = Completer<void>();
      final saving = repository.saveSnapshot(log([set('here'), set('late')]));
      await pumpEventQueue();

      await repository.resetSnapshot();
      slow.complete();
      await saving;

      expect((await phone.loadSnapshot()).sessions, isEmpty);
    });

    test('takes the plan on every phone with it', () async {
      final elsewhere = const WorkoutPreferences(reminderHour: 6).chosenOver(
        const WorkoutPreferences(),
        at: DateTime.now(),
      );
      server.store.snapshot = log([
        set('here'),
      ]).copyWith(preferences: elsewhere, updatedAt: () => DateTime(2030));

      final cleared = snapshotOf(await repository.resetSnapshot());
      await repository.saveSnapshot(cleared);

      expect(server.store.snapshot?.preferences.reminderHour, 19);
    });
  });

  group('when someone else signs in', () {
    final alex = log([set('alex')]);
    final maya = log([set('maya')]);

    setUp(() async {
      await repository.loadSnapshot();
      await repository.saveSnapshot(alex);
    });

    void become(String? uid) =>
        account.currentUser = uid == null ? null : FakePerson(uid: uid);

    WorkoutSnapshot? kept(String uid) {
      become(uid);
      return server.store.snapshot;
    }

    test('nothing still waiting to go up ends up with them', () async {
      final slow = server.holding = Completer<void>();
      final first = repository.saveSnapshot(log([set('alex'), set('late')]));
      final second = repository.saveSnapshot(
        log([set('alex'), set('late'), set('later')]),
      );
      await pumpEventQueue();
      become('maya');
      final loading = repository.loadSnapshot();
      slow.complete();
      await Future.wait([first, second, loading]);
      await repository.saveSnapshot(maya);

      expect(idsIn(kept('maya')), {'maya'});
      expect(idsIn(await phone.loadSnapshot()), {'maya'});
      expect(idsIn(kept('alex')), containsAll(<String>{'alex'}));
      expect(idsIn(await phone.loadSnapshot()), {'alex', 'late', 'later'});
    });

    test('they never see or export what was there before', () async {
      become('maya');
      expect(snapshotOf(await repository.loadSnapshot()).sessions, isEmpty);
      final export = (await repository.exportJson()).getOrElse(() => '');
      expect(export, contains('dayTotals'));
      expect(export, isNot(contains('alex')));
    });

    test('a backup that arrives after signing out stays theirs', () async {
      final slow = server.holding = Completer<void>();
      final saving = repository.saveSnapshot(log([set('alex'), set('late')]));
      await pumpEventQueue();
      become(null);
      slow.complete();
      await saving;

      expect((await phone.loadSnapshot()).isEmpty, isTrue);
      become('alex');
      expect(idsIn(await phone.loadSnapshot()), {'alex', 'late'});
    });

    test(
      'leaves nobody else out when one person deletes their account',
      () async {
        become('maya');
        await phone.saveSnapshot(maya);

        await repository.clearLocal(uid: 'alex');

        expect(idsIn(await phone.loadSnapshot()), {'maya'});
        become('alex');
        expect((await phone.loadSnapshot()).isEmpty, isTrue);
      },
    );

    test('an account deleted during a backup leaves nothing here', () async {
      final slow = server.holding = Completer<void>();
      final saving = repository.saveSnapshot(log([set('alex'), set('late')]));
      await pumpEventQueue();
      await repository.clearLocal(uid: 'alex');
      slow.complete();
      await saving;

      expect((await phone.loadSnapshot()).isEmpty, isTrue);
    });
  });

  // A phone in a gym basement: sets are logged one after another while the
  // connection comes, goes and stalls.
  Glados(
    any.listWithLengthInRange(1, 25, any.intInRange(0, 6)),
  ).test('no order of saves and signal ever loses a set', (moves) async {
    start();
    final logged = <WorkoutSession>[];
    final elsewhere = <WorkoutSession>[];
    final saves = <Future<void>>[];
    await repository.loadSnapshot();
    for (final (index, move) in moves.indexed) {
      switch (move) {
        case 0:
          server.isReachable = !server.isReachable;
        case 1:
          server.holding ??= Completer<void>();
        case 2:
          server.holding?.complete();
          server.holding = null;
        case 3:
          // Another phone reads what is there and adds a set of its own.
          elsewhere.add(set('elsewhere-$index', hour: index % 24));
          server.store.snapshot = (server.store.snapshot ?? log([])).mergeWith(
            log([elsewhere.last]),
          );
        default:
          logged.add(set('set-$index', hour: index % 24));
          saves.add(repository.saveSnapshot(log(logged)));
          // On the phone before anything else happens.
          await pumpEventQueue(times: 1);
          expect(
            idsIn(await phone.loadSnapshot()),
            containsAll({for (final session in logged) session.id}),
          );
      }
      await pumpEventQueue(times: 3);
    }
    server.holding?.complete();
    server
      ..holding = null
      ..isReachable = true;
    await Future.wait(saves);
    await repository.saveSnapshot(log(logged));

    final ids = {
      for (final session in [...logged, ...elsewhere]) session.id,
    };
    expect(idsIn(server.store.snapshot), ids);
    expect(idsIn(await phone.loadSnapshot()), ids);
  });
}
