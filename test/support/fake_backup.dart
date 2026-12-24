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

import 'fake_snapshot_store.dart';

/// The way from one phone to the server, which a test can slow down or cut.
///
/// Like the real one it goes by who is signed in at the moment something is
/// sent, whoever it was meant for.
class FakeBackup extends Fake implements PushlogApiClient {
  FakeBackup({
    Map<String, FakeSnapshotStore>? server,
    String Function()? signedIn,
  }) : _server = server ?? {},
       _signedIn = signedIn ?? (() => 'alex');

  final Map<String, FakeSnapshotStore> _server;
  final String Function() _signedIn;

  /// What the server has for whoever is signed in.
  FakeSnapshotStore get store =>
      _server.putIfAbsent(_signedIn(), FakeSnapshotStore.new);

  bool isReachable = true;

  /// Whether anything can be sent, for signal that is only good enough to
  /// read with.
  bool canUpload = true;

  /// Once the app is closed nothing leaves it, and nothing gets back to it.
  bool isClosed = false;

  /// Set to hold every answer back until it completes.
  Completer<void>? holding;

  /// Runs just before something is stored, once: the moment in which another
  /// phone can get in first.
  void Function()? beforeStoring;

  /// The next thing sent arrives, and the phone never hears that it did.
  bool losesNextAnswer = false;

  Future<void> _travel() async {
    await holding?.future;
    if (isClosed || !isReachable) throw const SocketException('No signal');
  }

  @override
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? query,
  }) async {
    final store = this.store;
    await _travel();
    final stored = store.read();
    if (stored == null) {
      throw const PushlogApiException(
        statusCode: 404,
        code: 'snapshot_not_found',
        message: 'No workout snapshot exists for this user.',
      );
    }
    return stored;
  }

  @override
  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final store = this.store;
    final sent = jsonDecode(jsonEncode(body)) as Map<String, dynamic>;
    await _travel();
    if (!canUpload) throw const SocketException('Cut off');
    final interrupt = beforeStoring;
    beforeStoring = null;
    interrupt?.call();
    final answer = store.replace(sent);
    if (losesNextAnswer) {
      losesNextAnswer = false;
      throw TimeoutException('Stored, and nobody heard');
    }
    if (answer == null) {
      throw const PushlogApiException(
        statusCode: 409,
        code: 'snapshot_changed',
        message: 'Another device has saved since.',
      );
    }
    return answer;
  }
}
