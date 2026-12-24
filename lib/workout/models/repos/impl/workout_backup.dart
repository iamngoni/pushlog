//
//  pushlog
//  workout_backup.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:pushlog/core/services/pushlog_api_client.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/workout/models/data/workout_snapshot.dart';

/// One person's training on the server, as this phone last saw it.
///
/// Every upload says which copy it was built on. If another phone has saved
/// since, the server turns it down. This then reads what the other phone
/// left, brings the two together and sends that instead, so nothing is ever
/// stored over something this phone has not seen.
class WorkoutBackup {
  WorkoutBackup({
    required this.uid,
    required PushlogApiClient api,
    required bool Function() isSignedIn,
  }) : _api = api,
       _isSignedIn = isSignedIn;

  /// Whose training this is.
  final String uid;

  static const String _path = '/v1/workout-snapshot';

  /// What the server answers when another phone has saved since.
  static const String _changedCode = 'snapshot_changed';

  /// How often another phone may get in first before this one leaves it for
  /// the next save.
  static const int _mostTries = 4;

  /// Runs [upload] once everything asked for before it has finished. Two at
  /// a time would only turn each other down.
  Future<T> inTurn<T>(Future<T> Function() upload) {
    final result = _turns.then((_) => upload());
    _turns = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  /// Has the next upload start by reading what the server has now.
  void lookAgain() => _seen = null;

  /// Puts [mine] on the server together with what is already there, and
  /// gives back the two as one.
  ///
  /// [savedAt] is when someone last did something on this phone. Without it
  /// this is only to see what there is, and what is on the server stays as
  /// old as it was.
  ///
  /// Null once [uid] has signed out. Requests go out as whoever is signed in
  /// at that moment, so anything sent later would end up with someone else.
  Future<WorkoutSnapshot?> keep(
    WorkoutSnapshot mine, {
    DateTime? savedAt,
  }) async {
    // With nothing to send, looking is all there is to do.
    if (mine.isEmpty) lookAgain();
    for (var tries = 1; ; tries++) {
      if (!_isSignedIn()) return null;
      final seen = _seen ??= await _read();
      if (!_isSignedIn()) return null;

      final theirs = seen.snapshot;
      if (mine.isEmpty) {
        return theirs?.copyWith(lastSyncedAt: DateTime.now()) ?? mine;
      }
      final both = theirs == null ? mine : mine.mergeWith(theirs);
      try {
        return await _send(
          both.copyWith(updatedAt: () => savedAt ?? both.updatedAt),
          basedOn: seen.hash,
        );
      } on PushlogApiException catch (error) {
        if (error.code != _changedCode) rethrow;
        lookAgain();
        if (tries == _mostTries) rethrow;
      }
    }
  }

  Future<({WorkoutSnapshot? snapshot, String? hash})> _read() async {
    try {
      final answer = await _api.get(_path);
      final snapshot = answer['snapshot'];
      final meta = answer['meta'];
      return (
        snapshot: snapshot is Map
            ? WorkoutSnapshot.fromJson(Map<String, dynamic>.from(snapshot))
            : null,
        hash: meta is Map ? meta['contentHash'] as String? : null,
      );
    } on PushlogApiException catch (error) {
      if (error.statusCode != 404) rethrow;
      return (snapshot: null, hash: null);
    }
  }

  Future<WorkoutSnapshot> _send(
    WorkoutSnapshot snapshot, {
    required String? basedOn,
  }) async {
    final now = DateTime.now();
    final sent = snapshot.copyWith(lastSyncedAt: now);
    final answer = await _api.put(
      _path,
      body: {
        'snapshot': sent.toJson(),
        'basedOn': basedOn,
        'clientContext': {
          'dayKey': dayKeyOf(now),
          'weekKey': dayKeyOf(mondayOf(now)),
        },
      },
    );
    _seen = (snapshot: sent, hash: answer['contentHash'] as String?);
    return sent;
  }

  final PushlogApiClient _api;
  final bool Function() _isSignedIn;

  /// What the server had when this phone last read it or wrote to it. Null
  /// until it has.
  ({WorkoutSnapshot? snapshot, String? hash})? _seen;

  Future<void> _turns = Future.value();
}
