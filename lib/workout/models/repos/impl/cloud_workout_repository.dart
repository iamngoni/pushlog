import 'dart:async';
import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pushlog/core/models/data/application_error.dart';
import 'package:pushlog/core/services/pushlog_api_client.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';
import 'package:pushlog/workout/models/data/workout_snapshot.dart';
import 'package:pushlog/workout/models/repos/abs/workout_repository.dart';
import 'package:pushlog/workout/models/repos/impl/local_workout_repository.dart';
import 'package:pushlog/workout/models/repos/impl/workout_backup.dart';

/// Keeps training on the phone, and backs it up.
///
/// The copy on the phone is always written first and always enough to run
/// the app. The server is a backup and the way two devices meet, so losing
/// signal costs nothing but the time of the last backup.
class CloudWorkoutRepository implements WorkoutRepository {
  CloudWorkoutRepository({
    required this.localRepository,
    required this.auth,
    required this.api,
  });

  final LocalWorkoutRepository localRepository;
  final FirebaseAuth auth;
  final PushlogApiClient api;

  /// Counts what this phone has saved, so a slow upload can tell that
  /// something newer has been saved since it set off.
  int _revision = 0;

  /// Everyone who signs in gets one of their own. Nothing of the last
  /// person's that is still waiting to go up can end up with the next.
  WorkoutBackup? _backup;

  @override
  Future<Either<ApplicationError, WorkoutSnapshot>> loadFromPhone() async {
    try {
      final stored = await localRepository.loadSnapshot();
      return Right(stored.normalized());
    } on Exception catch (error, stackTrace) {
      return _failed('load', error, stackTrace);
    }
  }

  @override
  Future<Either<ApplicationError, WorkoutSnapshot>> loadSnapshot() async {
    final revision = _revision;
    final backup = _backupOfWhoeverIsSignedIn()?..lookAgain();
    final WorkoutSnapshot local;
    try {
      final stored = await localRepository.loadSnapshot(scope: backup?.uid);
      local = stored.normalized();
    } on Exception catch (error, stackTrace) {
      return _failed('load', error, stackTrace);
    }
    if (backup == null) return Right(local);

    try {
      return Right(await _backUp(local, to: backup, revision: revision));
    } on Exception catch (error, stackTrace) {
      // Nothing on the phone and no way to reach the backup: there may well
      // be a history, so do not present an empty one as if it were real.
      if (local.isEmpty) return _failed('load', error, stackTrace);
      log(
        'workout backup unreachable, continuing from this phone',
        error: error,
        stackTrace: stackTrace,
      );
      return Right(local);
    }
  }

  @override
  Future<Either<ApplicationError, WorkoutSnapshot>> saveSnapshot(
    WorkoutSnapshot snapshot,
  ) async {
    final revision = ++_revision;
    final backup = _backupOfWhoeverIsSignedIn();
    try {
      final mine = snapshot.normalized();
      await localRepository.saveSnapshot(mine, scope: backup?.uid);
      if (backup == null) return Right(mine);
      return Right(
        await _backUp(
          mine,
          to: backup,
          revision: revision,
          savedAt: DateTime.now(),
        ),
      );
    } on Exception catch (error, stackTrace) {
      return _failed('save', error, stackTrace);
    }
  }

  @override
  Future<Either<ApplicationError, WorkoutSnapshot>> resetSnapshot() async {
    final now = DateTime.now();
    final cleared = WorkoutSnapshot(
      // Changed now, so that no other phone brings the old plan back.
      preferences: WorkoutPreferences.startingOver(at: now),
      historyClearedAt: now,
      updatedAt: now,
    );
    // An upload that is still under way must not put any of it back.
    _revision++;
    try {
      await localRepository.resetScopedData();
      await localRepository.saveSnapshot(cleared);
      return Right(cleared);
    } on Exception catch (error, stackTrace) {
      return _failed('reset', error, stackTrace);
    }
  }

  @override
  Future<Either<ApplicationError, Unit>> clearLocal({
    required String uid,
  }) async {
    // Here too, an upload that is still under way must not undo it.
    _revision++;
    try {
      await localRepository.resetScopedData(scope: uid);
      return const Right(unit);
    } on Exception catch (error, stackTrace) {
      return _failed('clear', error, stackTrace);
    }
  }

  @override
  Future<Either<ApplicationError, String>> exportJson() async {
    try {
      // The copy on the phone is written before anything else, so there is
      // never more to be had elsewhere.
      final snapshot = await localRepository.loadSnapshot();
      return Right(snapshot.normalized().toPrettyJson());
    } on Exception catch (error, stackTrace) {
      return _failed('export', error, stackTrace);
    }
  }

  WorkoutBackup? _backupOfWhoeverIsSignedIn() {
    final uid = auth.currentUser?.uid;
    if (uid == null) return _backup = null;
    final last = _backup;
    if (last != null && last.uid == uid) return last;
    return _backup = WorkoutBackup(
      uid: uid,
      api: api,
      isSignedIn: () => auth.currentUser?.uid == uid,
    );
  }

  /// Brings [mine] and the server's copy together, and keeps the result on
  /// this phone too.
  Future<WorkoutSnapshot> _backUp(
    WorkoutSnapshot mine, {
    required WorkoutBackup to,
    required int revision,
    DateTime? savedAt,
  }) => to.inTurn(() async {
    // Something newer is waiting its turn and carries this with it.
    if (revision != _revision) return mine;
    final uploaded = await to.keep(mine, savedAt: savedAt);
    if (uploaded == null) return mine;
    // Nothing an older app did here is left to send.
    final kept = uploaded.copyWith(updatedAt: () => null);
    // A set logged while this was in the air is already on the phone. Writing
    // the uploaded copy over it would lose that set.
    if (revision == _revision) {
      await localRepository.saveSnapshot(kept, scope: to.uid);
    }
    return kept;
  });

  Left<ApplicationError, T> _failed<T>(
    String action,
    Exception error,
    StackTrace stackTrace,
  ) {
    log('workout $action error', error: error, stackTrace: stackTrace);
    return Left(
      error is PushlogApiException
          ? ApplicationError(message: error.message, code: error.code)
          : ApplicationError.storageError(error.toString()),
    );
  }
}
