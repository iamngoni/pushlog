//
//  pushlog
//  fake_account.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mocktail/mocktail.dart';

/// The accounts side of a phone: one made-up person, and the two ways they
/// can sign in.
class FakeAccount extends Fake implements FirebaseAuth {
  FakeAccount({required this.person, bool isSignedIn = true})
    : currentUser = isSignedIn ? person : null;

  final FakePerson person;

  final StreamController<User?> _changes = StreamController.broadcast();

  @override
  User? currentUser;

  void _become(User? user) => _changes.add(currentUser = user);

  @override
  Stream<User?> authStateChanges() => _changes.stream;

  @override
  Future<UserCredential> signInWithProvider(AuthProvider provider) async {
    person._signIn();
    _become(person);
    return FakeCredential();
  }

  @override
  Future<UserCredential> signInWithCredential(AuthCredential credential) =>
      signInWithProvider(GoogleAuthProvider());

  @override
  Future<void> signOut() async => _become(null);

  Future<void> close() => _changes.close();
}

class FakePerson extends Fake implements User {
  FakePerson({required this.uid, this.email});

  @override
  final String uid;

  @override
  final String? email;

  @override
  String? get displayName => null;

  @override
  String? get photoURL => null;

  int timesConfirmed = 0;
  bool isDeleted = false;

  /// Set when the sheet that asks them to sign in again is closed.
  bool refusesToConfirm = false;

  /// How many more times the phone gets through to where the accounts are
  /// kept. Null while nothing is wrong with the signal.
  int? callsLeft;

  /// Nothing can be deleted on a sign-in of more than a few minutes ago.
  DateTime signedInAt = DateTime.now().subtract(const Duration(days: 1));

  /// How many tokens anyone has been given. Each says which one it is, so the
  /// server can tell which came first.
  static int tokensGiven = 0;

  int _token = ++tokensGiven;

  /// A token is no good any more after an hour, and they get a new one.
  void letAnHourPass() {
    _token = ++tokensGiven;
    signedInAt = signedInAt.subtract(const Duration(hours: 1));
  }

  void _signIn() {
    _token = ++tokensGiven;
    signedInAt = DateTime.now();
  }

  /// The account this person is signed in with, told when they delete it.
  FakeAccount? account;

  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async {
    if (forceRefresh) {
      _reach();
      _token = ++tokensGiven;
    }
    return 'token-$_token';
  }

  @override
  Future<IdTokenResult> getIdTokenResult([bool forceRefresh = false]) async =>
      FakeToken(signedInAt);

  @override
  List<UserInfo> get providerData => const [];

  @override
  Future<UserCredential> reauthenticateWithProvider(
    AuthProvider provider,
  ) async {
    if (refusesToConfirm) {
      throw FirebaseAuthException(code: 'web-context-canceled');
    }
    _reach();
    timesConfirmed++;
    _signIn();
    return FakeCredential();
  }

  @override
  Future<void> reload() async => _reach();

  @override
  Future<void> delete() async {
    _reach();
    if (DateTime.now().difference(signedInAt) > const Duration(minutes: 5)) {
      throw FirebaseAuthException(code: 'requires-recent-login');
    }
    isDeleted = true;
    account?._become(null);
  }

  /// Someone who was deleted from another phone is signed out of this one
  /// the first time it asks about them.
  void _reach() {
    final left = callsLeft;
    if (left == 0) {
      throw FirebaseAuthException(code: 'network-request-failed');
    }
    if (left != null) callsLeft = left - 1;
    if (isDeleted) {
      account?._become(null);
      throw FirebaseAuthException(code: 'user-not-found');
    }
  }
}

class FakeCredential extends Fake implements UserCredential {}

class FakeToken extends Fake implements IdTokenResult {
  FakeToken(this.authTime);

  @override
  final DateTime? authTime;
}

class FakeGoogle extends Fake implements GoogleSignIn {
  @override
  Future<void> initialize({
    String? clientId,
    String? serverClientId,
    String? nonce,
    String? hostedDomain,
  }) async {}

  @override
  Future<GoogleSignInAccount?>? attemptLightweightAuthentication({
    bool reportAllExceptions = false,
  }) => null;

  @override
  Future<GoogleSignInAccount> authenticate({
    List<String> scopeHint = const [],
  }) async => FakeGoogleAccount();

  @override
  Future<void> signOut() async {}
}

class FakeGoogleAccount extends Fake implements GoogleSignInAccount {
  @override
  GoogleSignInAuthentication get authentication =>
      const GoogleSignInAuthentication(idToken: 'google');
}
