import 'package:glados/glados.dart';
import 'package:pushlog/auth/models/user_profile.dart';
import 'package:pushlog/auth/services/profile_service.dart';
import 'package:pushlog/core/services/pushlog_api_client.dart';
import 'package:pushlog/core/services/storage_service.dart';
import 'package:pushlog/workout/models/data/workout_snapshot.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_account.dart';
import '../../support/fake_server.dart';

void main() {
  /// The profile side of the app on a phone where nothing but [stored] is
  /// kept between one launch and the next.
  Future<({ProfileService service, FakePerson person, FakeServer server})>
  launch(FakeServer server) async {
    final person = FakePerson(uid: server.me.uid);
    return (
      service: ProfileService(
        PushlogApiClient(
          auth: FakeAccount(person: person),
          transport: server.answer,
        ),
        storage: StorageService(await SharedPreferences.getInstance()),
      ),
      person: person,
      server: server,
    );
  }

  group('who was last here', () {
    Glados2(
      any.intInRange(0, 5000),
      any.choose(const [null, 'https://photos.example/me.png']),
    ).test('is known on the next launch, and to nobody else', (
      number,
      photo,
    ) async {
      SharedPreferences.setMockInitialValues(const {});
      final me = UserProfile(
        uid: 'uid-$number',
        email: 'someone$number@example.com',
        username: 'Someone_$number',
        usernameLower: 'someone_$number',
        photoUrl: photo,
        todayCount: number % 90,
        weekCount: number % 400,
        totalAllTime: number,
        createdAt: DateTime.utc(2026, 1, 1 + number % 300),
      );
      final first = await launch(FakeServer(me: me));
      expect(first.service.remembered(me.uid), isNull);
      await first.service.ensureProfileShell(first.person);

      final offline = FakeServer(me: me)..isReachable = false;
      final next = await launch(offline);
      expect(next.service.remembered('uid-${number + 1}'), isNull);
      expect(next.service.remembered(me.uid), me);
      expect(await next.service.watchProfile(me.uid).first, me);

      await next.service.forget();
      expect(next.service.remembered(me.uid), isNull);
      final last = await launch(offline);
      expect(last.service.remembered(me.uid), isNull);
    });

    test('is not believed when it cannot be read', () async {
      for (final damaged in const ['', '{', '[]', '{"uid": 4}']) {
        SharedPreferences.setMockInitialValues({'pushlog_profile': damaged});
        final phone = await launch(
          FakeServer(
            me: const UserProfile(uid: 'me', username: 'me'),
          ),
        );
        expect(phone.service.remembered('me'), isNull);
      }
    });
  });

  group('an account that was deleted', () {
    Glados(any.intInRange(1, 500)).test(
      'stays gone on this phone until that is finished, and no other does',
      (number) async {
        SharedPreferences.setMockInitialValues(const {});
        final uid = 'uid-$number';
        final server = FakeServer(me: UserProfile(uid: uid));
        final phone = await launch(server);
        expect(phone.service.isDeleted(uid), isFalse);
        await phone.service.deleteAccountData(uid: uid);
        expect(server.isDeleted, isTrue);

        final next = await launch(server);
        expect(next.service.isDeleted(uid), isTrue);
        for (final other in ['uid-${number + 1}', '${uid}0', 'guest']) {
          expect(next.service.isDeleted(other), isFalse);
          await next.service.finishDeleting(other);
        }
        // They can leave, and it is still so when they come back.
        await next.service.forget();
        expect(next.service.isDeleted(uid), isTrue);
        await next.service.finishDeleting(uid);
        expect(next.service.isDeleted(uid), isFalse);
      },
    );

    test('is in use again once someone has picked a name', () async {
      SharedPreferences.setMockInitialValues(const {});
      final server = FakeServer(me: const UserProfile(uid: 'me'));
      final phone = await launch(server);
      server.deleteAccount();
      expect(await phone.service.hasStartedAgain(phone.person), isFalse);
      // A phone that was left signed in has sent its copy back.
      server.isDeleted = false;
      expect(await phone.service.hasStartedAgain(phone.person), isFalse);
      server
        ..deleteAccount()
        ..startAgain('someone', const WorkoutSnapshot());
      expect(await phone.service.hasStartedAgain(phone.person), isTrue);
      server.isReachable = false;
      await expectLater(
        phone.service.hasStartedAgain(phone.person),
        throwsA(isA<Exception>()),
      );
    });

    test('is not one that the server never heard about', () async {
      SharedPreferences.setMockInitialValues(const {});
      final phone = await launch(
        FakeServer(me: const UserProfile(uid: 'me'))..isReachable = false,
      );
      await expectLater(
        phone.service.deleteAccountData(uid: 'me'),
        throwsA(isA<Exception>()),
      );
      expect(phone.service.isDeleted('me'), isFalse);
    });
  });

  test('a new name reaches whoever is watching', () async {
    SharedPreferences.setMockInitialValues(const {});
    final phone = await launch(
      FakeServer(
        me: const UserProfile(uid: 'me', username: 'before'),
      ),
    );
    final names = <String?>[];
    final watching = phone.service
        .watchProfile('me')
        .listen((profile) => names.add(profile.username));
    addTearDown(watching.cancel);
    await pumpEventQueue();
    final claim = await phone.service.claimUsername(
      user: phone.person,
      username: 'after',
    );
    await pumpEventQueue();
    expect(claim.success, isTrue);
    expect(names, ['before', 'after']);
  });

  test('watching says so when there is nothing to show', () async {
    SharedPreferences.setMockInitialValues(const {});
    final phone = await launch(
      FakeServer(me: const UserProfile(uid: 'me'))..isReachable = false,
    );
    await expectLater(
      phone.service.watchProfile('me'),
      emitsError(isA<Exception>()),
    );
  });

  group('ProfileService.normalizeUsername', () {
    test('lowercases valid usernames', () {
      expect(
        ProfileService.normalizeUsername('PushKing'),
        'pushking',
      );
    });

    test('trims surrounding whitespace', () {
      expect(
        ProfileService.normalizeUsername('  push_king_99  '),
        'push_king_99',
      );
    });

    test('keeps letters, digits, and underscores', () {
      expect(
        ProfileService.normalizeUsername('a1_b2_c3'),
        'a1_b2_c3',
      );
    });

    test('rejects usernames shorter than 3 characters', () {
      expect(ProfileService.normalizeUsername('ab'), isNull);
    });

    test('rejects usernames longer than 20 characters', () {
      expect(
        ProfileService.normalizeUsername('a' * 21),
        isNull,
      );
      expect(
        ProfileService.normalizeUsername('a' * 20),
        'a' * 20,
      );
    });

    test('rejects special characters and spaces', () {
      expect(ProfileService.normalizeUsername('push king'), isNull);
      expect(ProfileService.normalizeUsername('push-king'), isNull);
      expect(ProfileService.normalizeUsername('push.king'), isNull);
      expect(ProfileService.normalizeUsername('@pushking'), isNull);
    });

    test('rejects empty input', () {
      expect(ProfileService.normalizeUsername(''), isNull);
      expect(ProfileService.normalizeUsername('   '), isNull);
    });
  });
}
