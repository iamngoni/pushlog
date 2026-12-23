//
//  pushlog
//  fake_watch.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:mocktail/mocktail.dart';
import 'package:pushlog/platform/watch/watch_entry.dart';
import 'package:pushlog/platform/watch/watch_service.dart';
import 'package:pushlog/platform/watch/watch_state.dart';
import 'package:pushlog/platform/watch/watch_today.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// A watch, and the half of the phone it talks to.
///
/// The watch keeps every entry until the phone names it. The phone keeps the
/// ones it has been handed until the app says they are in the log. Both can
/// go on while the app is closed.
class FakeWatch extends Fake implements WatchService {
  final StreamController<WatchStatus> reports = StreamController.broadcast();

  bool isPaired = true;

  /// Everything the app has asked it to show, oldest first.
  final List<WatchToday> shown = [];

  /// On the watch, not yet confirmed.
  final List<WatchEntry> onWatch = [];

  /// Handed to the phone, not yet in the log.
  final List<WatchEntry> onPhone = [];

  bool isForgotten = false;

  /// The set it is following, and how many reps it shows for it.
  String? following;
  int repsShown = 0;

  /// Who keeps the finished set for the health app.
  HealthKitWriteOwner keeper = HealthKitWriteOwner.phone;

  /// Finished sets it kept, and the ones it threw away.
  final List<String> kept = [];
  final List<String> dropped = [];

  int _timesPressed = 0;

  void add(WatchEntry entry) => onWatch.add(entry);

  /// The watch comes into range and hands over what it is still holding.
  void deliver() {
    for (final entry in onWatch) {
      if (onPhone.any((waiting) => waiting.id == entry.id)) continue;
      onPhone.add(entry);
    }
    reports.add(_report());
  }

  /// A button on the watch, during a set or after it.
  void press(String action, {int value = 0}) {
    _timesPressed++;
    reports.add(_report(action: action, value: value));
  }

  void measure({required double heartRate, required double calories}) =>
      reports.add(_report(heartRate: heartRate, calories: calories));

  WatchStatus _report({
    String action = '',
    int value = 0,
    double heartRate = 0,
    double calories = 0,
  }) => WatchStatus(
    isSupported: true,
    isPaired: isPaired,
    isAppInstalled: isPaired,
    isReachable: isPaired,
    statusLabel: '',
    waitingEntries: onPhone.length,
    controlSequence: _timesPressed,
    controlAction: action,
    controlValue: value,
    currentHeartRate: heartRate,
    activeCalories: calories,
  );

  @override
  Stream<WatchStatus> statuses() => reports.stream;

  @override
  Future<WatchStatus> status() async => _report();

  @override
  Future<void> showToday(WatchToday today) async {
    shown.add(today);
    onWatch.removeWhere((entry) => today.kept.contains(entry.id));
  }

  @override
  Future<List<WatchEntry>> waitingEntries() async => [...onPhone];

  @override
  Future<void> entriesKept(List<String> ids) async =>
      onPhone.removeWhere((entry) => ids.contains(entry.id));

  @override
  Future<void> forget() async {
    isForgotten = true;
    onWatch.clear();
    onPhone.clear();
  }

  @override
  Future<WatchStatus> beginLiveWorkout({
    required String sessionId,
    required DateTime startedAt,
    required bool preferWatch,
  }) async {
    following = sessionId;
    return _report();
  }

  @override
  Future<void> sendLiveUpdate({
    required String sessionId,
    required int reps,
    required Duration elapsed,
    required String phase,
    required String trackingState,
    required bool isPaused,
    List<RepMark> marks = const [],
    int? target,
  }) async => repsShown = reps;

  @override
  Future<HealthKitWriteOwner> stopLiveWorkout({
    required String sessionId,
    required int reps,
    required Duration duration,
    required DateTime endedAt,
  }) async {
    repsShown = reps;
    return keeper;
  }

  @override
  Future<HealthKitWriteOwner> commitStoppedWorkout({
    required String sessionId,
    required int reps,
    int? effortScore,
  }) async {
    following = null;
    repsShown = reps;
    kept.add(sessionId);
    return keeper;
  }

  @override
  Future<void> discardStoppedWorkout({required String sessionId}) async {
    following = null;
    dropped.add(sessionId);
  }

  @override
  Future<void> cancelLiveWorkout({required String sessionId}) async {
    following = null;
    dropped.add(sessionId);
  }
}
