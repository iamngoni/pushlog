import 'dart:async';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' show Right, unit;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pushlog/auth/models/account_deletion.dart';
import 'package:pushlog/auth/models/user_profile.dart';
import 'package:pushlog/auth/services/auth_service.dart';
import 'package:pushlog/auth/services/profile_service.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/core/services/competition_notification_service.dart';
import 'package:pushlog/core/services/pushlog_api_client.dart';
import 'package:pushlog/core/services/reminder_service.dart';
import 'package:pushlog/platform/watch/watch_service.dart';
import 'package:pushlog/weight/models/repos/abs/weight_repository.dart';
import 'package:pushlog/workout/models/repos/abs/workout_repository.dart';

class _MockAuthService extends Mock implements AuthService {}

class _MockProfileService extends Mock implements ProfileService {}

class _MockReminderService extends Mock implements ReminderService {}

class _MockAlertService extends Mock
    implements CompetitionNotificationService {}

class _MockWatchService extends Mock implements WatchService {}

class _MockWorkoutRepository extends Mock implements WorkoutRepository {}

class _MockWeightRepository extends Mock implements WeightRepository {}

class _MockUser extends Mock implements User {}

void main() {
  late AuthService authService;
  late ProfileService profileService;
  late ReminderService reminderService;
  late CompetitionNotificationService alertService;
  late WatchService watchService;
  late WorkoutRepository workoutRepository;
  late WeightRepository weightRepository;
  late User user;

  setUpAll(() {
    registerFallbackValue(_MockUser());
  });

  setUp(() {
    authService = _MockAuthService();
    profileService = _MockProfileService();
    reminderService = _MockReminderService();
    alertService = _MockAlertService();
    watchService = _MockWatchService();
    workoutRepository = _MockWorkoutRepository();
    weightRepository = _MockWeightRepository();
    user = _MockUser();

    when(() => authService.initialize()).thenAnswer((_) async {});
    when(
      () => authService.authStateChanges(),
    ).thenAnswer((_) => const Stream<User?>.empty());
    when(() => authService.currentUser).thenReturn(user);
    when(() => user.uid).thenReturn('uid-123');
    when(() => user.email).thenReturn('push@test.com');
    when(() => user.displayName).thenReturn('Push Tester');
    when(() => user.photoURL).thenReturn(null);
    when(() => reminderService.cancelAllManaged()).thenAnswer((_) async {});
    when(
      () => alertService.syncForUser(
        uid: any(named: 'uid'),
        enabled: any(named: 'enabled'),
      ),
    ).thenAnswer((_) async => false);
    when(watchService.forget).thenAnswer((_) async {});
    when(profileService.forget).thenAnswer((_) async {});
    when(() => profileService.remembered(any())).thenReturn(null);
    when(() => profileService.isDeleted(any())).thenReturn(false);
    when(() => profileService.finishDeleting(any())).thenAnswer((_) async {});
    when(authService.confirmIdentity).thenAnswer((_) async {});
    when(
      () => workoutRepository.clearLocal(uid: any(named: 'uid')),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => weightRepository.clearLocal(uid: any(named: 'uid')),
    ).thenAnswer((_) async {});
  });

  blocTest<AuthCubit, AuthState>(
    'deletes account data before deleting the auth user',
    build: () {
      when(() => profileService.ensureProfileShell(any())).thenAnswer(
        (_) async {},
      );
      when(() => profileService.watchProfile('uid-123')).thenAnswer(
        (_) => const Stream<UserProfile>.empty(),
      );
      when(
        () => profileService.deleteAccountData(uid: 'uid-123'),
      ).thenAnswer((_) async {});
      when(() => authService.deleteCurrentUser()).thenAnswer((_) async {});
      return AuthCubit(
        authService: authService,
        profileService: profileService,
        reminderService: reminderService,
        alertService: alertService,
        watchService: watchService,
        workoutRepository: workoutRepository,
        weightRepository: weightRepository,
      );
    },
    wait: const Duration(milliseconds: 10),
    act: (cubit) async =>
        expect(await cubit.deleteAccount(), AccountDeletion.done),
    verify: (_) {
      verifyInOrder([
        () => authService.confirmIdentity(),
        () => profileService.deleteAccountData(uid: 'uid-123'),
        () => authService.deleteCurrentUser(),
        () => alertService.syncForUser(uid: 'uid-123', enabled: false),
        () => workoutRepository.clearLocal(uid: 'uid-123'),
        () => weightRepository.clearLocal(uid: 'uid-123'),
        () => reminderService.cancelAllManaged(),
        () => profileService.forget(),
        () => watchService.forget(),
        () => profileService.finishDeleting('uid-123'),
      ]);
    },
  );

  blocTest<AuthCubit, AuthState>(
    'deletes nothing when they back out of signing in again',
    build: () {
      when(() => profileService.ensureProfileShell(any())).thenAnswer(
        (_) async {},
      );
      when(() => profileService.watchProfile('uid-123')).thenAnswer(
        (_) => const Stream<UserProfile>.empty(),
      );
      when(authService.confirmIdentity).thenThrow(
        const GoogleSignInException(code: GoogleSignInExceptionCode.canceled),
      );
      return AuthCubit(
        authService: authService,
        profileService: profileService,
        reminderService: reminderService,
        alertService: alertService,
        watchService: watchService,
        workoutRepository: workoutRepository,
        weightRepository: weightRepository,
      );
    },
    wait: const Duration(milliseconds: 10),
    act: (cubit) async =>
        expect(await cubit.deleteAccount(), AccountDeletion.backedOut),
    verify: (_) {
      verifyNever(() => profileService.deleteAccountData(uid: 'uid-123'));
      verifyNever(() => authService.deleteCurrentUser());
      verifyNever(() => workoutRepository.clearLocal(uid: 'uid-123'));
      verifyNever(() => watchService.forget());
    },
  );

  blocTest<AuthCubit, AuthState>(
    'signing out stops their alerts and takes their day off the watch',
    build: () {
      when(() => profileService.ensureProfileShell(any())).thenAnswer(
        (_) async {},
      );
      when(() => profileService.watchProfile('uid-123')).thenAnswer(
        (_) => const Stream<UserProfile>.empty(),
      );
      when(authService.signOut).thenAnswer((_) async {});
      return AuthCubit(
        authService: authService,
        profileService: profileService,
        reminderService: reminderService,
        alertService: alertService,
        watchService: watchService,
        workoutRepository: workoutRepository,
        weightRepository: weightRepository,
      );
    },
    wait: const Duration(milliseconds: 10),
    act: (cubit) => cubit.signOut(),
    // The server only takes this phone off the list while it can tell who
    // is asking.
    verify: (_) => verifyInOrder([
      () => alertService.syncForUser(uid: 'uid-123', enabled: false),
      () => authService.signOut(),
      () => reminderService.cancelAllManaged(),
      () => profileService.forget(),
      () => watchService.forget(),
    ]),
  );

  group('on the page that asks for a name', () {
    late Completer<UsernameClaimResult> answer;
    late AuthCubit cubit;

    setUp(() async {
      answer = Completer();
      when(
        () => profileService.ensureProfileShell(any()),
      ).thenAnswer((_) async {});
      when(
        () => profileService.watchProfile('uid-123'),
      ).thenAnswer((_) => Stream.value(const UserProfile(uid: 'uid-123')));
      when(
        () => profileService.claimUsername(
          user: user,
          username: any(named: 'username'),
        ),
      ).thenAnswer((_) => answer.future);
      when(authService.signOut).thenAnswer((_) async {});
      cubit = AuthCubit(
        authService: authService,
        profileService: profileService,
        reminderService: reminderService,
        alertService: alertService,
        watchService: watchService,
        workoutRepository: workoutRepository,
        weightRepository: weightRepository,
      );
      await pumpEventQueue();
      expect(cubit.state, isA<AuthNeedsUsername>());
    });

    tearDown(() => cubit.close());

    test('says why a name could not be had', () async {
      unawaited(cubit.claimUsername('maya'));
      answer.complete(const UsernameClaimResult.failure('Taken.'));
      await pumpEventQueue();
      expect(
        cubit.state,
        isA<AuthNeedsUsername>()
            .having((state) => state.message, 'message', 'Taken.')
            .having((state) => state.isSubmitting, 'isSubmitting', isFalse),
      );
    });

    test('does not come back for someone who has signed out', () async {
      unawaited(cubit.claimUsername('maya'));
      await cubit.signOut();
      when(() => authService.currentUser).thenReturn(null);
      final left = cubit.state;
      answer.complete(const UsernameClaimResult.failure('No signal.'));
      await pumpEventQueue();
      expect(cubit.state, left);
    });

    test('can always be left', () async {
      when(() => authService.currentUser).thenReturn(null);
      await cubit.signOut();
      expect(cubit.state, const AuthSignedOut());
    });
  });

  testWidgets('signing out does not wait long for a server out of reach', (
    tester,
  ) async {
    when(
      () => profileService.ensureProfileShell(any()),
    ).thenAnswer((_) async {});
    when(
      () => profileService.watchProfile('uid-123'),
    ).thenAnswer((_) => const Stream<UserProfile>.empty());
    when(authService.signOut).thenAnswer((_) async {});
    when(
      () => alertService.syncForUser(uid: 'uid-123', enabled: false),
    ).thenAnswer((_) => Completer<bool>().future);
    final cubit = AuthCubit(
      authService: authService,
      profileService: profileService,
      reminderService: reminderService,
      alertService: alertService,
      watchService: watchService,
      workoutRepository: workoutRepository,
      weightRepository: weightRepository,
    );
    addTearDown(cubit.close);

    unawaited(cubit.signOut());
    await tester.pump(AuthCubit.alertPatience ~/ 2);
    verifyNever(authService.signOut);

    await tester.pump(AuthCubit.alertPatience);
    verify(authService.signOut).called(1);
    verify(watchService.forget).called(1);
  });

  group('someone who has been here before', () {
    const known = UserProfile(uid: 'uid-123', username: 'pushtester');

    setUp(() {
      when(() => profileService.remembered('uid-123')).thenReturn(known);
      when(
        () => profileService.watchProfile('uid-123'),
      ).thenAnswer((_) => Stream.value(known));
    });

    AuthCubit build() => AuthCubit(
      authService: authService,
      profileService: profileService,
      reminderService: reminderService,
      alertService: alertService,
      watchService: watchService,
      workoutRepository: workoutRepository,
      weightRepository: weightRepository,
    );

    void failWith(Object error) => when(
      () => profileService.ensureProfileShell(any()),
    ).thenAnswer((_) => Future.error(error));

    blocTest<AuthCubit, AuthState>(
      'gets in without a connection',
      build: () {
        failWith(const SocketException('No signal'));
        return build();
      },
      wait: const Duration(milliseconds: 10),
      expect: () => const [AuthAuthenticated(known)],
    );

    blocTest<AuthCubit, AuthState>(
      'gets in while the server is having trouble',
      build: () {
        failWith(
          const PushlogApiException(
            statusCode: 503,
            code: 'unavailable',
            message: 'Service unavailable.',
          ),
        );
        return build();
      },
      wait: const Duration(milliseconds: 10),
      expect: () => const [AuthAuthenticated(known)],
    );

    blocTest<AuthCubit, AuthState>(
      'is stopped when the server turns them away',
      build: () {
        failWith(
          const PushlogApiException(
            statusCode: 401,
            code: 'authentication_required',
            message: 'Your session expired.',
          ),
        );
        return build();
      },
      wait: const Duration(milliseconds: 10),
      expect: () => const [
        AuthAuthenticated(known),
        AuthBlocked(message: 'Session expired. Sign in again.'),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'is told when they deleted the account on another phone',
      build: () {
        when(() => profileService.ensureProfileShell(any())).thenAnswer((_) {
          when(() => profileService.isDeleted('uid-123')).thenReturn(true);
          return Future.error(
            const PushlogApiException(
              statusCode: 401,
              code: 'account_deleted',
              message: 'This account has been deleted.',
            ),
          );
        });
        return build();
      },
      wait: const Duration(milliseconds: 10),
      expect: () => const [AuthAuthenticated(known), AuthDeleted()],
    );

    blocTest<AuthCubit, AuthState>(
      'is asked for a name if the server has since lost it',
      build: () {
        when(() => profileService.watchProfile('uid-123')).thenAnswer(
          (_) => Stream.fromIterable(const [
            known,
            UserProfile(uid: 'uid-123'),
          ]),
        );
        when(
          () => profileService.ensureProfileShell(any()),
        ).thenAnswer((_) async {});
        return build();
      },
      wait: const Duration(milliseconds: 10),
      expect: () => [
        const AuthAuthenticated(known),
        isA<AuthNeedsUsername>(),
      ],
    );
  });

  test(
    'a slow answer about the last person is not given to the next',
    () async {
      final next = _MockUser();
      when(() => next.uid).thenReturn('uid-456');
      when(() => next.email).thenReturn('next@test.com');
      final changes = StreamController<User?>();
      addTearDown(changes.close);
      when(() => authService.authStateChanges()).thenAnswer(
        (_) => changes.stream,
      );
      final slow = Completer<void>();
      when(
        () => profileService.ensureProfileShell(user),
      ).thenAnswer((_) => slow.future);
      when(
        () => profileService.ensureProfileShell(next),
      ).thenAnswer((_) async {});
      when(() => profileService.watchProfile('uid-456')).thenAnswer(
        (_) =>
            Stream.value(const UserProfile(uid: 'uid-456', username: 'next')),
      );
      final cubit = AuthCubit(
        authService: authService,
        profileService: profileService,
        reminderService: reminderService,
        alertService: alertService,
        watchService: watchService,
        workoutRepository: workoutRepository,
        weightRepository: weightRepository,
      );
      addTearDown(cubit.close);
      await pumpEventQueue();

      when(() => authService.currentUser).thenReturn(next);
      changes.add(next);
      await pumpEventQueue();
      slow.complete();
      await pumpEventQueue();

      expect(
        cubit.state,
        const AuthAuthenticated(UserProfile(uid: 'uid-456', username: 'next')),
      );
      verifyNever(() => profileService.watchProfile('uid-123'));
    },
  );

  group('changing a username', () {
    late AuthCubit cubit;

    setUp(() async {
      when(() => profileService.ensureProfileShell(any())).thenAnswer(
        (_) async {},
      );
      when(() => profileService.watchProfile('uid-123')).thenAnswer(
        (_) => Stream.value(
          const UserProfile(uid: 'uid-123', username: 'pushtester'),
        ),
      );
      cubit = AuthCubit(
        authService: authService,
        profileService: profileService,
        reminderService: reminderService,
        alertService: alertService,
        watchService: watchService,
        workoutRepository: workoutRepository,
        weightRepository: weightRepository,
      );
      await pumpEventQueue();
      expect(cubit.state, isA<AuthAuthenticated>());
    });

    tearDown(() => cubit.close());

    void answer(UsernameClaimResult result) => when(
      () => profileService.claimUsername(
        user: user,
        username: any(named: 'username'),
      ),
    ).thenAnswer((_) async => result);

    test('says what stood in the way', () async {
      answer(const UsernameClaimResult.failure('That one is taken.'));
      expect(await cubit.changeUsername('maya'), 'That one is taken.');
      expect(cubit.state, isA<AuthAuthenticated>());
    });

    test('says nothing once the name is theirs', () async {
      answer(const UsernameClaimResult.success());
      expect(await cubit.changeUsername('alexmoves'), isNull);
    });
  });

  blocTest<AuthCubit, AuthState>(
    'emits blocked state when the Worker rejects profile setup',
    build: () {
      when(() => profileService.ensureProfileShell(any())).thenThrow(
        const PushlogApiException(
          statusCode: 403,
          code: 'forbidden',
          message: 'Profile access was denied.',
        ),
      );
      return AuthCubit(
        authService: authService,
        profileService: profileService,
        reminderService: reminderService,
        alertService: alertService,
        watchService: watchService,
        workoutRepository: workoutRepository,
        weightRepository: weightRepository,
      );
    },
    wait: const Duration(milliseconds: 10),
    expect: () => const [
      AuthLoading(),
      AuthBlocked(
        message: 'Profile access was denied.',
      ),
    ],
  );

  blocTest<AuthCubit, AuthState>(
    'emits blocked state when the Worker is unavailable',
    build: () {
      when(() => profileService.ensureProfileShell(any())).thenAnswer(
        (_) async {},
      );
      when(() => profileService.watchProfile(any())).thenAnswer(
        (_) => Stream<UserProfile>.error(
          const PushlogApiException(
            statusCode: 503,
            code: 'unavailable',
            message: 'Service unavailable.',
          ),
        ),
      );
      return AuthCubit(
        authService: authService,
        profileService: profileService,
        reminderService: reminderService,
        alertService: alertService,
        watchService: watchService,
        workoutRepository: workoutRepository,
        weightRepository: weightRepository,
      );
    },
    wait: const Duration(milliseconds: 10),
    expect: () => const [
      AuthLoading(),
      AuthBlocked(
        message:
            'Could not reach Pushlog. Check your connection and try again.',
      ),
    ],
  );

  blocTest<AuthCubit, AuthState>(
    'does not expose raw Google sign-in exceptions',
    build: () {
      when(() => authService.currentUser).thenReturn(null);
      when(authService.signInWithGoogle).thenThrow(
        const GoogleSignInException(
          code: GoogleSignInExceptionCode.canceled,
          description: '[16] Account reauth failed.',
        ),
      );
      return AuthCubit(
        authService: authService,
        profileService: profileService,
        reminderService: reminderService,
        alertService: alertService,
        watchService: watchService,
        workoutRepository: workoutRepository,
        weightRepository: weightRepository,
      );
    },
    wait: const Duration(milliseconds: 10),
    act: (cubit) async {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await cubit.signInWithGoogle();
    },
    expect: () => const [
      AuthSignedOut(),
      AuthLoading(),
      AuthSignedOut(
        message: 'Google sign-in could not finish. Try again.',
      ),
    ],
  );
}
