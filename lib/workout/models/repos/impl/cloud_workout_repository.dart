import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pushlog/core/models/data/application_error.dart';
import 'package:pushlog/core/services/pushlog_api_client.dart';
import 'package:pushlog/workout/models/data/workout_snapshot.dart';
import 'package:pushlog/workout/models/repos/abs/workout_repository.dart';
import 'package:pushlog/workout/models/repos/impl/local_workout_repository.dart';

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

  static const String _path = '/v1/workout-snapshot';

  final LocalWorkoutRepository localRepository;
  final FirebaseAuth auth;
  final PushlogApiClient api;

  WorkoutSnapshot? _memorySnapshot;

  /// Counts saves, so a slow upload can tell that something newer has been
  /// saved since it set off.
  int _revision = 0;

  /// Uploads go one at a time. Two in flight could land in either order.
  Future<void> _uploads = Future.value();

  /// False until this device has seen what the server holds. Uploading
  /// before then could erase a set logged on another phone.
  bool _hasSeenServer = false;

  @override
  Future<Either<ApplicationError, WorkoutSnapshot>> loadSnapshot() async {
    // Also runs when someone else signs in on this phone.
    _hasSeenServer = false;
    final WorkoutSnapshot local;
    try {
      local = (await localRepository.loadSnapshot()).normalized();
    } on Exception catch (error, stackTrace) {
      return _failed('load', error, stackTrace);
    }

    if (auth.currentUser == null) return Right(_remember(local));

    try {
      return Right(_remember(await _meetServer(local)));
    } on Exception catch (error, stackTrace) {
      // Nothing on the phone and no way to reach the backup: there may well
      // be a history, so do not present an empty one as if it were real.
      if (local.isEmpty) return _failed('load', error, stackTrace);
      log(
        'workout backup unreachable, continuing from this phone',
        error: error,
        stackTrace: stackTrace,
      );
      return Right(_remember(local));
    }
  }

  @override
  Future<Either<ApplicationError, WorkoutSnapshot>> saveSnapshot(
    WorkoutSnapshot snapshot,
  ) async {
    final revision = ++_revision;
    try {
      final saved = snapshot.normalized().copyWith(updatedAt: DateTime.now());
      _remember(saved);
      await localRepository.saveSnapshot(saved);
      if (auth.currentUser == null) return Right(saved);

      return Right(
        await _inTurn(() async {
          // Something newer is waiting its turn and carries this with it.
          if (revision != _revision) return saved;
          return _hasSeenServer ? _upload(saved) : _meetServer(saved);
        }),
      );
    } on Exception catch (error, stackTrace) {
      return _failed('save', error, stackTrace);
    }
  }

  @override
  Future<Either<ApplicationError, WorkoutSnapshot>> resetSnapshot() async {
    final cleared = WorkoutSnapshot(historyClearedAt: DateTime.now());
    try {
      await localRepository.resetScopedData();
      await localRepository.saveSnapshot(cleared);
    } on Exception catch (error, stackTrace) {
      return _failed('reset', error, stackTrace);
    }
    // It is cleared here either way. Without signal the server hears about
    // it on the next backup.
    final backedUp = await saveSnapshot(cleared);
    return Right(backedUp.getOrElse(() => cleared));
  }

  @override
  Future<Either<ApplicationError, Unit>> clearLocal({
    required String uid,
  }) async {
    _memorySnapshot = null;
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
      final snapshot =
          _memorySnapshot ??
          (await loadSnapshot()).getOrElse(() => const WorkoutSnapshot());
      return Right(
        const JsonEncoder.withIndent('  ').convert(snapshot.toJson()),
      );
    } on Exception catch (error, stackTrace) {
      return _failed('export', error, stackTrace);
    }
  }

  /// Merges what the server has with [local], and leaves both the same.
  Future<WorkoutSnapshot> _meetServer(WorkoutSnapshot local) async {
    final revision = _revision;
    final remote = await _download();
    _hasSeenServer = true;
    if (remote == null) {
      return local.isEmpty ? local : _upload(local);
    }
    if (local.isEmpty) {
      final restored = remote.copyWith(
        lastSyncedAt: remote.lastSyncedAt ?? DateTime.now(),
      );
      if (revision == _revision) await localRepository.saveSnapshot(restored);
      return restored;
    }
    return _upload(local.mergeWith(remote));
  }

  Future<WorkoutSnapshot?> _download() async {
    try {
      final response = await api.get(_path);
      final value = response['snapshot'];
      if (value is! Map) return null;
      return WorkoutSnapshot.fromJson(Map<String, dynamic>.from(value));
    } on PushlogApiException catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<WorkoutSnapshot> _upload(WorkoutSnapshot snapshot) async {
    final revision = _revision;
    final now = DateTime.now();
    final synced = snapshot.copyWith(lastSyncedAt: now);
    await api.put(
      _path,
      body: {
        'snapshot': synced.toJson(),
        'clientContext': {
          'dayKey': _dayKey(now),
          'weekKey': _dayKey(
            DateTime(now.year, now.month, now.day - (now.weekday - 1)),
          ),
        },
      },
    );
    // A set logged while this was in the air is already on the phone. Writing
    // the uploaded copy over it would lose that set.
    if (revision == _revision) {
      await localRepository.saveSnapshot(synced);
      _remember(synced);
    }
    return synced;
  }

  Future<T> _inTurn<T>(Future<T> Function() upload) {
    final result = _uploads.then((_) => upload());
    _uploads = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  WorkoutSnapshot _remember(WorkoutSnapshot snapshot) =>
      _memorySnapshot = snapshot;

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

  String _dayKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
