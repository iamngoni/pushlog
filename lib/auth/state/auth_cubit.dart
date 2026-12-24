import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:pushlog/auth/models/account_deletion.dart';
import 'package:pushlog/auth/models/user_profile.dart';
import 'package:pushlog/auth/services/auth_service.dart';
import 'package:pushlog/auth/services/profile_service.dart';
import 'package:pushlog/core/services/competition_notification_service.dart';
import 'package:pushlog/core/services/pushlog_api_client.dart';
import 'package:pushlog/core/services/reminder_service.dart';
import 'package:pushlog/platform/watch/watch_service.dart';
import 'package:pushlog/weight/models/repos/abs/weight_repository.dart';
import 'package:pushlog/workout/models/repos/abs/workout_repository.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required AuthService authService,
    required ProfileService profileService,
    required ReminderService reminderService,
    required CompetitionNotificationService alertService,
    required WatchService watchService,
    required WorkoutRepository workoutRepository,
    required WeightRepository weightRepository,
  }) : _authService = authService,
       _profileService = profileService,
       _reminderService = reminderService,
       _alertService = alertService,
       _watchService = watchService,
       _workoutRepository = workoutRepository,
       _weightRepository = weightRepository,
       super(const AuthLoading()) {
    unawaited(_initialize());
  }

  final AuthService _authService;
  final ProfileService _profileService;
  final ReminderService _reminderService;
  final CompetitionNotificationService _alertService;
  final WatchService _watchService;
  final WorkoutRepository _workoutRepository;
  final WeightRepository _weightRepository;

  /// How long signing out waits for the server to stop their alerts. Someone
  /// handing a phone back with a poor signal should not stand there for it.
  static const Duration alertPatience = Duration(seconds: 6);

  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<UserProfile>? _profileSubscription;

  /// Counts sign-ins and sign-outs, so a slow answer about the last one does
  /// not arrive in the middle of the next.
  int _turn = 0;

  Future<void> _initialize() async {
    try {
      await _authService.initialize();
      _authSubscription = _authService.authStateChanges().listen(
        _handleAuthChanged,
        onError: (Object error, StackTrace _) {
          emit(
            AuthSignedOut(
              message: _messageForError(error),
            ),
          );
        },
      );
      await _handleAuthChanged(_authService.currentUser);
    } on Object catch (error) {
      emit(AuthSignedOut(message: _messageForError(error)));
    }
  }

  Future<void> signInWithGoogle() async {
    await _signIn(_authService.signInWithGoogle);
  }

  Future<void> signInWithApple() async {
    await _signIn(_authService.signInWithApple);
  }

  Future<void> signOut() async {
    emit(const AuthLoading());
    // Before the server can no longer tell who is asking. Otherwise this
    // phone goes on getting the alerts of someone who has left it.
    final uid = _authService.currentUser?.uid;
    if (uid != null) {
      await _alertService
          .syncForUser(uid: uid, enabled: false)
          .timeout(alertPatience, onTimeout: () => false);
    }
    await _authService.signOut();
    // Firebase has nothing to say when there was nobody to sign out.
    if (uid == null) emit(const AuthSignedOut());
    if (uid != null && _profileService.isDeleted(uid)) {
      // They may come back with the same sign-in, to start again.
      await _clearThisPhone(uid);
    } else {
      await _forgetThemOnThisPhone();
    }
  }

  /// Deletes what the server has of them, then their sign-in, and then what
  /// is on this phone.
  ///
  /// When it is cut off after the first of those, they get to finish it: that
  /// is [AuthDeleted], and this is what it asks for again.
  Future<AccountDeletion> deleteAccount() async {
    final user = _authService.currentUser;
    if (user == null) return AccountDeletion.failed;
    final uid = user.uid;
    final isFinishing = _profileService.isDeleted(uid);
    try {
      if (isFinishing && !await _authService.isStillThere()) {
        // Another phone has finished it, and only this one is left to clear.
        await _authService.signOut();
      } else {
        // Anything that can say no goes before anything that cannot be
        // undone.
        await _authService.confirmIdentity();
        if (isFinishing && await _profileService.hasStartedAgain(user)) {
          await _clearThisPhone(uid);
          return AccountDeletion.startedAgain;
        }
        // Once more when finishing: another phone may have sent it something
        // since. And before the sign-in, or there is nobody left to ask as.
        await _profileService.deleteAccountData(uid: uid);
        await _authService.deleteCurrentUser();
      }
    } on Exception catch (error) {
      final isDeleted = _profileService.isDeleted(uid);
      if (isDeleted) await _stopAtDeleted();
      if (AuthService.isBackingOut(error)) return AccountDeletion.backedOut;
      return isDeleted ? AccountDeletion.unfinished : AccountDeletion.failed;
    }

    await _alertService.syncForUser(uid: uid, enabled: false);
    await _clearThisPhone(uid);
    return AccountDeletion.done;
  }

  /// Nobody is to be reminded to train on an account that is gone.
  Future<void> _stopAtDeleted() async {
    if (isClosed || _authService.currentUser == null) return;
    emit(const AuthDeleted());
    await _reminderService.cancelAllManaged();
  }

  /// Takes all there is of a deleted account off this phone.
  Future<void> _clearThisPhone(String uid) async {
    await _workoutRepository.clearLocal(uid: uid);
    await _weightRepository.clearLocal(uid: uid);
    await _forgetThemOnThisPhone();
    await _profileService.finishDeleting(uid);
  }

  /// Only when they chose to leave. Being signed out for any other reason
  /// must not lose reps still on their way from the watch.
  Future<void> _forgetThemOnThisPhone() async {
    await _reminderService.cancelAllManaged();
    await _profileService.forget();
    await _watchService.forget();
  }

  Future<void> retryBootstrap() async {
    await _handleAuthChanged(_authService.currentUser);
  }

  Future<void> claimUsername(String username) async {
    final currentState = state;
    if (currentState is! AuthNeedsUsername) return;

    final user = _authService.currentUser;
    if (user == null) {
      emit(
        const AuthSignedOut(
          message: 'Session expired. Sign in again.',
        ),
      );
      return;
    }

    emit(currentState.copyWith(isSubmitting: true));
    final result = await _profileService.claimUsername(
      user: user,
      username: username,
    );
    // They need not have waited for it.
    if (isClosed || _authService.currentUser?.uid != user.uid) return;
    if (!result.success) {
      emit(
        currentState.copyWith(
          isSubmitting: false,
          message: result.message,
        ),
      );
    }
  }

  /// Gives someone who is signed in a different username. Answers with what
  /// stood in the way, or null once the name is theirs.
  Future<String?> changeUsername(String username) async {
    final user = _authService.currentUser;
    if (user == null || state is! AuthAuthenticated) {
      return 'Session expired. Sign in again.';
    }
    final result = await _profileService.claimUsername(
      user: user,
      username: username,
    );
    return result.success ? null : result.message;
  }

  Future<void> _signIn(
    Future<UserCredential?> Function() action,
  ) async {
    emit(const AuthLoading());
    try {
      await action();
    } on FirebaseAuthException catch (error) {
      emit(
        AuthSignedOut(
          message: error.message ?? 'Unable to sign in right now.',
        ),
      );
    } on Object catch (error) {
      emit(AuthSignedOut(message: _messageForError(error)));
    }
  }

  Future<void> _handleAuthChanged(User? user) async {
    final turn = ++_turn;
    await _profileSubscription?.cancel();
    _profileSubscription = null;

    if (user == null) {
      await _reminderService.cancelAllManaged();
      emit(const AuthSignedOut());
      return;
    }

    if (_profileService.isDeleted(user.uid)) return _stopAtDeleted();

    // Someone who has been here before goes straight in. Their training is
    // on this phone, and there may be no signal where they do it.
    final remembered = _profileService.remembered(user.uid);
    final isKnown = remembered != null && !remembered.needsUsername;
    if (!isKnown) emit(const AuthLoading());
    try {
      if (!isKnown) await _profileService.ensureProfileShell(user);
      if (isClosed || turn != _turn) return;
      _profileSubscription = _profileService
          .watchProfile(user.uid)
          .listen(_onProfile, onError: _onProfileFailed);
      if (isKnown) await _profileService.ensureProfileShell(user);
    } on Object catch (error) {
      if (turn == _turn) _onProfileFailed(error);
    }
  }

  void _onProfile(UserProfile profile) {
    final user = _authService.currentUser;
    if (user == null) {
      emit(const AuthSignedOut());
    } else if (profile.needsUsername) {
      emit(
        AuthNeedsUsername(
          uid: user.uid,
          email: user.email,
          displayName: profile.displayName ?? user.displayName,
          photoUrl: profile.photoUrl ?? user.photoURL,
        ),
      );
    } else {
      emit(AuthAuthenticated(profile));
    }
  }

  /// Not reaching the server is no reason to shut anyone out of what is on
  /// their own phone. Being turned away by it is.
  void _onProfileFailed(Object error, [StackTrace? _]) {
    if (isClosed) return;
    final uid = _authService.currentUser?.uid;
    if (uid != null && _profileService.isDeleted(uid)) {
      unawaited(_stopAtDeleted());
      return;
    }
    final isRefused =
        error is PushlogApiException &&
        (error.statusCode == 401 || error.statusCode == 403);
    if (state is AuthAuthenticated && !isRefused) return;
    emit(AuthBlocked(message: _messageForError(error)));
  }

  String _messageForError(Object error) {
    if (error is FirebaseAuthException) {
      if (_isAppleOAuthError(error)) {
        return 'Apple sign-in is not configured correctly for this build.';
      }
      if (error.code == 'requires-recent-login') {
        return 'Sign in again before deleting this account.';
      }
      return error.message ?? 'Unable to sign in right now.';
    }

    if (error is PushlogApiException) {
      if (error.statusCode == 401) {
        return 'Session expired. Sign in again.';
      }
      if (error.statusCode >= 500) {
        return 'Could not reach Pushlog. Check your connection and try again.';
      }
      return error.message;
    }

    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'Account setup is temporarily blocked. Try again shortly.';
        case 'unavailable':
        case 'network-request-failed':
          return 'Could not reach the cloud. '
              'Check your connection and try again.';
        default:
          return error.message ?? 'Could not finish account setup right now.';
      }
    }

    if (error is GoogleSignInException) {
      switch (error.code) {
        case GoogleSignInExceptionCode.canceled:
          return 'Google sign-in could not finish. Try again.';
        case GoogleSignInExceptionCode.interrupted:
          return 'Google sign-in was interrupted. Try again.';
        case GoogleSignInExceptionCode.clientConfigurationError:
        case GoogleSignInExceptionCode.providerConfigurationError:
          return 'Google sign-in is not configured correctly for this build.';
        case GoogleSignInExceptionCode.uiUnavailable:
          return 'Google sign-in is unavailable on this device.';
        case GoogleSignInExceptionCode.userMismatch:
          return 'Sign out of Google on this device, then try again.';
        case GoogleSignInExceptionCode.unknownError:
          return 'Google sign-in failed. Try again.';
      }
    }

    final rawMessage = error.toString();
    if (rawMessage.contains('GIDCLIENTID')) {
      return 'Google sign-in is not configured for iOS yet.';
    }
    return rawMessage;
  }

  bool _isAppleOAuthError(FirebaseAuthException error) {
    final message = error.message?.toLowerCase() ?? '';
    return error.code == 'invalid-oauth-response' ||
        error.code == 'missing-or-invalid-nonce' ||
        (error.code == 'invalid-credential' && message.contains('apple'));
  }

  @override
  Future<void> close() async {
    await _authSubscription?.cancel();
    await _profileSubscription?.cancel();
    return super.close();
  }
}
