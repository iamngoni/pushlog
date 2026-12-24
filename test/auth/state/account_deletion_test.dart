//
//  pushlog
//  account_deletion_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/24.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/auth/models/account_deletion.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/injection.dart';
import 'package:pushlog/weight/models/repos/abs/weight_repository.dart';
import 'package:pushlog/workout/models/data/workout_snapshot.dart';
import 'package:pushlog/workout/models/repos/abs/workout_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/demo.dart';
import '../../support/fake_account.dart';
import '../../support/fake_camera.dart';
import '../../support/fake_phone.dart';
import '../../support/fake_server.dart';
import '../../support/fake_watch.dart';
import '../../support/fake_world.dart';
import '../../support/mocks.dart';

/// Someone deleting their account. The server, their sign-in and the signal
/// can each let them down on the way.
void main() {
  late FakeWorld world;
  late FakeServer server;
  late FakePerson person;
  late FakeReminders reminders;
  late FakeWatch watch;
  late AuthCubit auth;

  /// Starts the app, with whatever is still stored on this phone.
  Future<void> open() async {
    await world.register(
      info: MockAppInfo(),
      reminders: reminders,
      alerts: FakeAlerts(),
      health: FakeHealth(),
      camera: FakeCamera(),
      watch: watch,
      phone: FakePhone(),
    );
    auth = getIt<AuthCubit>();
    await pumpEventQueue();
  }

  Future<void> reopen() async {
    await auth.close();
    await open();
  }

  Future<void> signIn() async {
    await auth.signInWithGoogle();
    await pumpEventQueue();
  }

  /// The first morning of someone who starts from nothing.
  final newTraining = WorkoutSnapshot(
    sessions: [Demo.hand(Demo.now, 7)],
  ).normalized();

  /// This phone opens what they have now.
  Future<void> expectBackIn() async {
    await auth.retryBootstrap();
    await pumpEventQueue();
    expect(
      auth.state,
      isA<AuthAuthenticated>().having(
        (state) => state.profile.username,
        'username',
        'again',
      ),
    );
    final here = await getIt<WorkoutRepository>().loadSnapshot();
    expect(
      here.fold((_) => null, (snapshot) => snapshot.sessions),
      newTraining.sessions,
    );
    expect(server.snapshot!.sessions, newTraining.sessions);
    expect(await getIt<WeightRepository>().loadEntries(), isNotNull);
  }

  /// Someone with training and weigh-ins, on the server and on this phone.
  Future<void> start() async {
    SharedPreferences.setMockInitialValues(const {});
    world = FakeWorld(training: Demo.workout(todays: Demo.partOfToday));
    server = world.server..weighIns[dayKeyOf(Demo.today)] = 80400;
    person = world.account.person;
    reminders = FakeReminders();
    watch = FakeWatch();
    await open();
    await getIt<WorkoutRepository>().loadSnapshot();
    await getIt<WeightRepository>().loadEntries();
    await reminders.syncPreferences(server.snapshot!.preferences);
  }

  setUp(start);
  tearDown(() => auth.close());

  /// Where this phone keeps anything that names them.
  Future<Set<String>> kept() async {
    final phone = await SharedPreferences.getInstance();
    return {
      for (final key in phone.getKeys())
        if ('$key ${phone.get(key)}'.contains(Demo.me.uid)) key,
    };
  }

  Future<Set<String>> keptTraining() async => {
    for (final key in await kept())
      if (key.startsWith('pushlog.')) key,
  };

  Future<void> expectNothingLeft() async {
    expect(auth.state, isA<AuthSignedOut>());
    expect(server.isDeleted, isTrue);
    expect(server.snapshot, isNull);
    expect(person.isDeleted, isTrue);
    expect(watch.isForgotten, isTrue);
    expect(reminders.following, isNull);
    expect(await kept(), isEmpty);
  }

  /// The server lets go, and then the signal does.
  Future<void> beCutOff() async {
    person.callsLeft = 1;
    expect(await auth.deleteAccount(), AccountDeletion.unfinished);
    person.callsLeft = null;
    expect(server.isDeleted, isTrue);
    expect(person.isDeleted, isFalse);
    expect(auth.state, const AuthDeleted());
  }

  test('all of it goes at once when nothing is in the way', () async {
    expect(await keptTraining(), isNotEmpty);
    expect(await auth.deleteAccount(), AccountDeletion.done);
    await expectNothingLeft();
    expect(person.timesConfirmed, 1);
  });

  test('nothing goes when the server cannot be reached', () async {
    server.isReachable = false;
    final before = await kept();
    expect(await auth.deleteAccount(), AccountDeletion.failed);
    expect(auth.state, isA<AuthAuthenticated>());
    expect(person.isDeleted, isFalse);
    expect(await kept(), before);
  });

  test('cut off, it can be finished at once', () async {
    await beCutOff();
    expect(reminders.following, isNull);
    expect(await keptTraining(), isNotEmpty);

    person.callsLeft = 0;
    expect(await auth.deleteAccount(), AccountDeletion.unfinished);
    person.callsLeft = null;
    expect(await auth.deleteAccount(), AccountDeletion.done);
    await expectNothingLeft();
    expect(person.timesConfirmed, 1);
  });

  test('or much later, by someone the server takes for new', () async {
    await beCutOff();
    person.letAnHourPass();
    await reopen();
    expect(auth.state, const AuthDeleted());

    expect(await auth.deleteAccount(), AccountDeletion.done);
    await expectNothingLeft();
    expect(person.timesConfirmed, 2);
  });

  test('and that takes what another phone has sent since', () async {
    final elsewhere = server.snapshot;
    await beCutOff();
    person.letAnHourPass();
    server
      ..isDeleted = false
      ..snapshot = elsewhere;

    // Not before they have shown that it is them.
    person.refusesToConfirm = true;
    expect(await auth.deleteAccount(), AccountDeletion.backedOut);
    expect(auth.state, const AuthDeleted());
    expect(server.snapshot, elsewhere);

    person.refusesToConfirm = false;
    expect(await auth.deleteAccount(), AccountDeletion.done);
    await expectNothingLeft();
  });

  test(
    'signing out instead takes the copy, and they can start again',
    () async {
      await beCutOff();
      await auth.signOut();
      expect(auth.state, isA<AuthSignedOut>());
      expect(await kept(), isEmpty);
      expect(person.isDeleted, isFalse);

      await signIn();
      expect(auth.state, isA<AuthNeedsUsername>());
      expect(await keptTraining(), isEmpty);
    },
  );

  test('deleted on another phone, only this one is left to clear', () async {
    server.deleteAccount();
    person.isDeleted = true;

    await reopen();
    expect(auth.state, const AuthDeleted());
    expect(await keptTraining(), isNotEmpty);
    expect(await auth.deleteAccount(), AccountDeletion.done);
    await expectNothingLeft();
    expect(person.timesConfirmed, 0);
  });

  // Before 1.3.0 the server let go first, and then the sign-in was often too
  // old to be deleted. People were told to sign in again, and could carry on.
  group('an account that is in use again', () {
    setUp(() async {
      server.deleteAccount();
      await reopen();
      expect(auth.state, const AuthDeleted());
      server.startAgain('again', newTraining);
    });

    test('is not deleted by finishing with the last one', () async {
      expect(await auth.deleteAccount(), AccountDeletion.startedAgain);
      expect(server.isDeleted, isFalse);
      expect(person.isDeleted, isFalse);
      expect(await kept(), isEmpty);
      await expectBackIn();
    });

    test('not even by someone who signed in just before that', () async {
      person.signedInAt = DateTime.now();
      expect(await auth.deleteAccount(), AccountDeletion.startedAgain);
      expect(person.timesConfirmed, 0);
      await expectBackIn();
    });

    test('is there after signing out and in', () async {
      await auth.signOut();
      expect(await kept(), isEmpty);
      await signIn();
      await expectBackIn();
    });

    test('can be deleted too, by someone who asks for that', () async {
      expect(await auth.deleteAccount(), AccountDeletion.startedAgain);
      await expectBackIn();
      expect(await auth.deleteAccount(), AccountDeletion.done);
      await expectNothingLeft();
    });
  });

  // The signal, the server and the person can each stop it at any point. The
  // app can be closed and opened in between, and there is another phone.
  Glados(
    any.listWithLengthInRange(1, 25, any.intInRange(0, 18)),
    ExploreConfig(numRuns: 400),
  ).test('wherever it was cut off, only what was meant to go goes', (
    moves,
  ) async {
    await start();
    final elsewhere = server.snapshot!;
    var training = await keptTraining();
    var isKnownGone = false;
    for (final move in moves) {
      final wasStored = server.snapshot;
      final isInUse = !server.isDeleted && server.me.username == 'again';
      switch (move) {
        case 0 || 1 || 2:
          final outcome = await auth.deleteAccount();
          switch (outcome) {
            case AccountDeletion.done:
              if (isKnownGone) {
                expect(
                  isInUse,
                  isFalse,
                  reason: 'finishing never takes an account in use',
                );
              }
              await expectNothingLeft();
              return;
            case AccountDeletion.startedAgain:
              expect(isKnownGone && isInUse, isTrue);
              expect(server.snapshot, wasStored);
              training = const {};
              isKnownGone = false;
              await auth.retryBootstrap();
              await pumpEventQueue();
            case AccountDeletion.unfinished:
              expect(auth.state, const AuthDeleted());
              if (isInUse && isKnownGone) expect(server.snapshot, wasStored);
            case AccountDeletion.backedOut:
              expect(person.refusesToConfirm, isTrue);
              expect(server.snapshot, wasStored);
            case AccountDeletion.failed:
              // An answer that got lost is the one thing nobody can know.
              if (!server.losesAnswers) expect(server.snapshot, wasStored);
          }
        case 3:
          server.isReachable = !server.isReachable;
        case 4:
          server.losesAnswers = !server.losesAnswers;
        case 5 || 6 || 7 || 8:
          person.callsLeft = move - 4;
        case 9:
          person.callsLeft = person.callsLeft == null ? 0 : null;
        case 10:
          person.refusesToConfirm = !person.refusesToConfirm;
        case 11:
          person.letAnHourPass();
        case 12 || 13:
          await reopen();
        case 14:
          final wasGone = isKnownGone;
          await auth.signOut();
          if (wasGone) training = const {};
          isKnownGone = false;
          expect(await keptTraining(), training);
          await signIn();
        case 15:
          server.deleteAccount();
        case 16 when server.isDeleted || server.me.username == null:
          server.startAgain('again', newTraining);
        case 17 when server.isDeleted:
          server
            ..isDeleted = false
            ..snapshot = elsewhere;
      }

      if (auth.state is AuthDeleted) isKnownGone = true;
      if (isKnownGone) {
        expect(
          auth.state,
          const AuthDeleted(),
          reason: 'what was deleted never goes up again by itself',
        );
      }
      expect(
        await keptTraining(),
        training,
        reason: 'this phone keeps its copy until everything else has gone',
      );
    }

    server
      ..isReachable = true
      ..losesAnswers = false;
    person
      ..callsLeft = null
      ..refusesToConfirm = false;
    await reopen();
    if (auth.state is AuthNeedsUsername) {
      await auth.claimUsername('someone');
      await pumpEventQueue();
    }
    var outcome = await auth.deleteAccount();
    if (outcome == AccountDeletion.startedAgain) {
      await auth.retryBootstrap();
      await pumpEventQueue();
      expect(auth.state, isA<AuthAuthenticated>());
      outcome = await auth.deleteAccount();
    }
    expect(outcome, AccountDeletion.done);
    await expectNothingLeft();
  });
}
