//
//  pushlog
//  training_phone.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:glados/glados.dart' show pumpEventQueue;
import 'package:pushlog/workout/models/data/workout_preferences.dart';
import 'package:pushlog/workout/models/data/workout_snapshot.dart';
import 'package:pushlog/workout/models/repos/impl/cloud_workout_repository.dart';
import 'package:pushlog/workout/models/repos/impl/local_workout_repository.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

import 'fake_account.dart';
import 'fake_backup.dart';
import 'fake_phone.dart';
import 'fake_snapshot_store.dart';
import 'memory_storage.dart';

/// A phone with the app on it: its own storage, its own signal, and the
/// training that is on screen. Give two of them the same [server] and they
/// belong together.
class TrainingPhone {
  TrainingPhone(this.server, {String uid = 'alex'})
    : account = FakeAccount(person: FakePerson(uid: uid));

  /// Everyone's training on the server.
  final Map<String, FakeSnapshotStore> server;
  final FakeAccount account;
  final Map<String, String> disk = {};
  final FakeReminders reminders = FakeReminders();

  late MemoryStorage storage;
  late FakeBackup connection;
  late CloudWorkoutRepository repository;
  late WorkoutBloc app;

  bool _hasSignal = true;
  bool get hasSignal => _hasSignal;
  set hasSignal(bool value) => connection.isReachable = _hasSignal = value;

  /// Off for signal that is only good enough to read with.
  bool _canUpload = true;
  bool get canUpload => _canUpload;
  set canUpload(bool value) => connection.canUpload = _canUpload = value;

  WorkoutLoaded get screen => app.state as WorkoutLoaded;

  Set<String> get sets => {for (final set in screen.sessions) set.id};

  WorkoutPreferences get settings => screen.preferences;

  /// What would be there if the app were closed right now.
  Future<WorkoutSnapshot> onDisk({String uid = 'alex'}) =>
      LocalWorkoutRepository(
        storage: MemoryStorage(disk),
        scopeResolver: () => uid,
      ).loadSnapshot();

  /// Opens the app, closing it first if it was open. With [isSlow] signal
  /// nothing it asks for arrives until [letThrough].
  Future<void> open({bool isSlow = false}) async {
    if (_isOpen) close();
    _isOpen = true;
    storage = MemoryStorage(disk);
    connection =
        FakeBackup(
            server: server,
            signedIn: () => account.currentUser!.uid,
          )
          ..isReachable = _hasSignal
          ..canUpload = _canUpload;
    if (isSlow) slowDown();
    repository = CloudWorkoutRepository(
      localRepository: LocalWorkoutRepository(
        storage: storage,
        scopeResolver: () => account.currentUser?.uid ?? 'guest',
      ),
      auth: account,
      api: connection,
    );
    await show();
  }

  /// Swiped away. Whatever it was doing stops there.
  void close() {
    storage.isClosed = true;
    connection.isClosed = true;
    unawaited(app.close());
  }

  /// Someone else signs in, without the app being closed in between.
  Future<void> signInAs(String uid) async {
    unawaited(app.close());
    account.currentUser = FakePerson(uid: uid);
    await show();
  }

  Future<void> show() async {
    app = WorkoutBloc(repository: repository, reminderService: reminders)
      ..add(const LoadWorkoutDataEvent());
    await settle();
  }

  /// Does something, and waits for all that can happen without more signal.
  Future<void> press(WorkoutEvent event) async {
    app.add(event);
    await settle();
  }

  Future<void> count(String id, {int reps = 10}) => press(
    SaveLiveSessionEvent(
      sessionId: id,
      reps: reps,
      duration: Duration(seconds: reps * 3),
    ),
  );

  Future<void> choose(
    WorkoutPreferences Function(WorkoutPreferences settings) change,
  ) => press(UpdatePreferencesEvent(change(settings)));

  Future<void> backUp() => press(const SyncWorkoutDataEvent());

  /// Everything sent from now on takes until [letThrough].
  void slowDown() => connection.holding ??= Completer<void>();

  /// One more thing gets through, and then nothing does.
  void loseSignalAfterNextUpload() =>
      connection.beforeStoring = () => canUpload = false;

  Future<void> letThrough() async {
    connection.holding?.complete();
    connection.holding = null;
    await settle();
  }

  static Future<void> settle() => pumpEventQueue(times: 8);

  bool _isOpen = false;
}
