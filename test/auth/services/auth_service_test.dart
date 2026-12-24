import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pushlog/auth/services/auth_service.dart';

import '../../support/fake_account.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}

class _MockGoogleSignIn extends Mock implements GoogleSignIn {}

class _MockUserCredential extends Mock implements UserCredential {}

class _MockGoogleSignInAccount extends Mock implements GoogleSignInAccount {}

class _MockUser extends Mock implements User {}

const _googleServerClientId =
    '944029873089-nv4hobvbq0g1l5toi3damisvq6pqqeo1.apps.googleusercontent.com';

void main() {
  setUpAll(() {
    registerFallbackValue(AppleAuthProvider());
    registerFallbackValue(GoogleAuthProvider.credential(idToken: 'fallback'));
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  test('signInWithApple delegates to Firebase Apple provider', () async {
    final firebaseAuth = _MockFirebaseAuth();
    final googleSignIn = _MockGoogleSignIn();
    final userCredential = _MockUserCredential();
    final authService = AuthService(firebaseAuth, googleSignIn);

    when(
      () => firebaseAuth.signInWithProvider(any()),
    ).thenAnswer((_) async => userCredential);

    final result = await authService.signInWithApple();

    expect(result, userCredential);
    final provider = verify(
      () => firebaseAuth.signInWithProvider(captureAny()),
    ).captured.single;
    expect(provider, isA<AppleAuthProvider>());
  });

  group('leaving', () {
    late FirebaseAuth firebaseAuth;
    late User user;
    late GoogleSignIn google;
    late AuthService service;

    setUp(() {
      firebaseAuth = _MockFirebaseAuth();
      user = _MockUser();
      google = _MockGoogleSignIn();
      service = AuthService(firebaseAuth, google);
      when(() => firebaseAuth.currentUser).thenReturn(user);
      when(() => user.providerData).thenReturn(const []);
      when(
        () => user.reauthenticateWithProvider(any()),
      ).thenAnswer((_) async => _MockUserCredential());
      when(google.signOut).thenAnswer((_) async {});
    });

    /// What Firebase says each time it is asked. Null when it does it.
    void answer(Future<void> Function() call, List<String?> codes) {
      final left = [...codes];
      when(call).thenAnswer((_) async {
        final code = left.removeAt(0);
        if (code != null) throw FirebaseAuthException(code: code);
      });
    }

    Matcher failsWith(String code) => throwsA(
      isA<FirebaseAuthException>().having((error) => error.code, 'code', code),
    );

    test('asks who it is, unless they have only just said so', () async {
      final now = DateTime.now();
      var timesAsked = 0;
      when(() => user.reauthenticateWithProvider(any())).thenAnswer((_) async {
        timesAsked++;
        return _MockUserCredential();
      });
      for (final (signedInAt, times) in [
        (now, 0),
        (now.subtract(const Duration(minutes: 2)), 0),
        (now.subtract(const Duration(minutes: 4)), 1),
        // The clock on this phone is behind.
        (now.add(const Duration(minutes: 2)), 0),
        (now.add(const Duration(hours: 1)), 1),
        (null, 1),
      ]) {
        timesAsked = 0;
        when(
          () => user.getIdTokenResult(),
        ).thenAnswer((_) async => FakeToken(signedInAt));
        await service.confirmIdentity();
        expect(timesAsked, times, reason: 'signed in at $signedInAt');
      }
    });

    test('asks them to sign in once more only when it has to', () async {
      answer(user.delete, [null]);
      await service.deleteCurrentUser();
      verifyNever(() => user.reauthenticateWithProvider(any()));

      answer(user.delete, ['requires-recent-login', null]);
      await service.deleteCurrentUser();
      verify(() => user.reauthenticateWithProvider(any())).called(1);
      verify(google.signOut).called(2);
    });

    test('does not need Google to be on the phone', () async {
      when(google.signOut).thenThrow(PlatformException(code: 'Clear Failed'));
      when(firebaseAuth.signOut).thenAnswer((_) async {});
      answer(user.delete, [null]);
      await service.deleteCurrentUser();
      await service.signOut();
      verify(firebaseAuth.signOut).called(1);
      verify(google.signOut).called(2);
    });

    test('gives up on anything else', () async {
      answer(user.delete, ['network-request-failed']);
      await expectLater(
        service.deleteCurrentUser(),
        failsWith('network-request-failed'),
      );
      answer(user.delete, ['requires-recent-login', 'requires-recent-login']);
      await expectLater(
        service.deleteCurrentUser(),
        failsWith('requires-recent-login'),
      );
      verifyNever(google.signOut);
    });

    test('knows when another phone was first', () async {
      answer(user.reload, [null, 'user-not-found', 'user-token-expired']);
      expect(await service.isStillThere(), isTrue);
      expect(await service.isStillThere(), isFalse);
      // They have to sign in again, which is not the same as being gone.
      await expectLater(
        service.isStillThere(),
        failsWith('user-token-expired'),
      );
    });
  });

  test('closing the window is told apart from everything else', () {
    for (final code in GoogleSignInExceptionCode.values) {
      expect(
        AuthService.isBackingOut(GoogleSignInException(code: code)),
        code == GoogleSignInExceptionCode.canceled,
      );
    }
    for (final (code, isAnswer) in const [
      ('canceled', true),
      ('web-context-canceled', true),
      ('network-request-failed', false),
      ('user-mismatch', false),
    ]) {
      expect(
        AuthService.isBackingOut(FirebaseAuthException(code: code)),
        isAnswer,
      );
    }
    expect(AuthService.isBackingOut(const FormatException()), isFalse);
  });

  test('signInWithGoogle initializes Android with the web client id', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final firebaseAuth = _MockFirebaseAuth();
    final googleSignIn = _MockGoogleSignIn();
    final googleAccount = _MockGoogleSignInAccount();
    final userCredential = _MockUserCredential();
    final authService = AuthService(firebaseAuth, googleSignIn);

    when(
      () => googleSignIn.initialize(
        clientId: any(named: 'clientId'),
        serverClientId: any(named: 'serverClientId'),
      ),
    ).thenAnswer((_) async {});
    when(
      googleSignIn.attemptLightweightAuthentication,
    ).thenAnswer((_) => Future<GoogleSignInAccount?>.value());
    when(googleSignIn.authenticate).thenAnswer((_) async => googleAccount);
    when(
      () => googleAccount.authentication,
    ).thenReturn(const GoogleSignInAuthentication(idToken: 'id-token'));
    when(
      () => firebaseAuth.signInWithCredential(any()),
    ).thenAnswer((_) async => userCredential);

    final result = await authService.signInWithGoogle();

    expect(result, userCredential);
    verify(
      () => googleSignIn.initialize(
        serverClientId: _googleServerClientId,
      ),
    ).called(1);
  });
}
