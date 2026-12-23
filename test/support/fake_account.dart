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

  /// The account this person is signed in with, told when they delete it.
  FakeAccount? account;

  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async => 'token';

  @override
  UserMetadata get metadata => UserMetadata(0, 0);

  @override
  List<UserInfo> get providerData => const [];

  @override
  Future<UserCredential> reauthenticateWithProvider(
    AuthProvider provider,
  ) async {
    if (refusesToConfirm) {
      throw FirebaseAuthException(code: 'web-context-canceled');
    }
    timesConfirmed++;
    return FakeCredential();
  }

  @override
  Future<void> delete() async {
    isDeleted = true;
    account?._become(null);
  }
}

class FakeCredential extends Fake implements UserCredential {}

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
