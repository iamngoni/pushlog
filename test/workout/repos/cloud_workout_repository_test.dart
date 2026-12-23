import 'dart:async';

import 'package:dartz/dartz.dart' show Either;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:glados/glados.dart';
import 'package:mocktail/mocktail.dart' hide any;
import 'package:pushlog/core/models/data/application_error.dart';
import 'package:pushlog/core/services/storage_service.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';
import 'package:pushlog/workout/models/data/workout_snapshot.dart';
import 'package:pushlog/workout/models/repos/impl/cloud_workout_repository.dart';
import 'package:pushlog/workout/models/repos/impl/local_workout_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_backup.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}

class _MockUser extends Mock implements User {}

void main() {
  late LocalWorkoutRepository phone;
  late FakeBackup server;
  late CloudWorkoutRepository repository;
  var signedIn = 'alex';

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

  Future<void> start() async {
    // Nothing here may touch the real thing.
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService(await SharedPreferences.getInstance());
    final auth = _MockFirebaseAuth();
    final user = _MockUser();
    when(() => auth.currentUser).thenReturn(user);
    signedIn = 'alex';
    phone = LocalWorkoutRepository(
      storage: storage,
      scopeResolver: () => signedIn,
    );
    server = FakeBackup();
    repository = CloudWorkoutRepository(
      localRepository: phone,
      auth: auth,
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
    expect(server.snapshot?.dayTotals, {'2026-08-06': 24});
  });

  test('a new phone is filled from the server', () async {
    server.snapshot = log([set('elsewhere')]);

    expect(idsIn(snapshotOf(await repository.loadSnapshot())), {'elsewhere'});
    expect(idsIn(await phone.loadSnapshot()), {'elsewhere'});
  });

  test('starts without signal, and keeps what the server has', () async {
    await phone.saveSnapshot(log([set('here')]));
    server
      ..snapshot = log([set('elsewhere', hour: 6)])
      ..isReachable = false;

    final loaded = snapshotOf(await repository.loadSnapshot());
    expect(idsIn(loaded), {'here'});

    // Back in signal. The first backup must not write over the other phone.
    server.isReachable = true;
    final saved = await repository.saveSnapshot(
      loaded.copyWith(sessions: [...loaded.sessions, set('new', hour: 8)]),
    );
    expect(idsIn(snapshotOf(saved)), {'here', 'elsewhere', 'new'});
    expect(idsIn(server.snapshot), {'here', 'elsewhere', 'new'});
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
    expect(idsIn(server.snapshot), {'one', 'two'});
  });

  test('clearing the history reaches the server later if it has to', () async {
    await phone.saveSnapshot(log([set('here')]));
    server.snapshot = log([set('here')]);
    await repository.loadSnapshot();
    server.isReachable = false;

    final cleared = snapshotOf(await repository.resetSnapshot());
    expect(cleared.sessions, isEmpty);

    server.isReachable = true;
    // The app is opened again, still knowing that it was cleared.
    final reopened = snapshotOf(await repository.loadSnapshot());
    expect(reopened.sessions, isEmpty);
    expect(server.snapshot?.sessions, isEmpty);
  });

  test(
    'leaves nobody else out when one person deletes their account',
    () async {
      await phone.saveSnapshot(log([set('alex')]));
      signedIn = 'maya';
      await phone.saveSnapshot(log([set('maya')]));

      await repository.clearLocal(uid: 'alex');

      expect(idsIn(await phone.loadSnapshot()), {'maya'});
      signedIn = 'alex';
      expect((await phone.loadSnapshot()).isEmpty, isTrue);
    },
  );

  // A phone in a gym basement: sets are logged one after another while the
  // connection comes, goes and stalls.
  Glados(
    any.listWithLengthInRange(1, 25, any.intInRange(0, 5)),
  ).test('no order of saves and signal ever loses a set', (moves) async {
    await start();
    final logged = <WorkoutSession>[];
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
        default:
          logged.add(set('set-$index', hour: index % 24));
          saves.add(repository.saveSnapshot(log(logged)));
      }
      await pumpEventQueue(times: 3);
    }
    server.holding?.complete();
    server
      ..holding = null
      ..isReachable = true;
    await Future.wait(saves);

    final ids = {for (final session in logged) session.id};
    expect(idsIn(await phone.loadSnapshot()), ids);
    await repository.saveSnapshot(log(logged));
    expect(idsIn(server.snapshot), ids);
  });
}
