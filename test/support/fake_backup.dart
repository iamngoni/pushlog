//
//  pushlog
//  fake_backup.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:mocktail/mocktail.dart';
import 'package:pushlog/core/services/pushlog_api_client.dart';
import 'package:pushlog/workout/models/data/workout_snapshot.dart';

/// The server's half of a backup: one snapshot, kept as the text that was
/// sent, behind a connection a test can slow down or cut.
class FakeBackup extends Fake implements PushlogApiClient {
  String? stored;

  bool isReachable = true;

  /// Set to hold every answer back until it completes.
  Completer<void>? holding;

  int uploads = 0;

  WorkoutSnapshot? get snapshot => stored == null
      ? null
      : WorkoutSnapshot.fromJson(
          Map<String, dynamic>.from(jsonDecode(stored!) as Map),
        );

  set snapshot(WorkoutSnapshot? value) =>
      stored = value == null ? null : jsonEncode(value.toJson());

  Future<void> _travel() async {
    await holding?.future;
    if (!isReachable) throw const SocketException('No signal');
  }

  @override
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? query,
  }) async {
    await _travel();
    final snapshot = stored;
    if (snapshot == null) {
      throw const PushlogApiException(
        statusCode: 404,
        code: 'snapshot_not_found',
        message: 'No workout snapshot exists for this user.',
      );
    }
    return {'snapshot': jsonDecode(snapshot)};
  }

  @override
  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final sent = jsonEncode(body!['snapshot']);
    await _travel();
    stored = sent;
    uploads++;
    return const {'status': 'stored'};
  }
}
