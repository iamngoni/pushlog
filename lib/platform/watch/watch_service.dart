import 'package:flutter/services.dart';
import 'package:pushlog/platform/watch/watch_entry.dart';
import 'package:pushlog/platform/watch/watch_state.dart';
import 'package:pushlog/platform/watch/watch_today.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// The Apple Watch or Wear OS app, through whichever phone this is.
///
/// Nothing here throws. A phone with no watch is the usual case, and never
/// a reason to stop someone from training.
class WatchService {
  WatchService({
    MethodChannel methodChannel = const MethodChannel(channelName),
    EventChannel eventChannel = const EventChannel(eventChannelName),
  }) : _methodChannel = methodChannel,
       _eventChannel = eventChannel;

  static const channelName = 'pushlog/watch';
  static const eventChannelName = 'pushlog/watch/events';

  final MethodChannel _methodChannel;
  final EventChannel _eventChannel;

  /// One stream for the whole app. A second one from the same channel would
  /// take the phone's side away from the first when it closed.
  late final Stream<WatchStatus> _statuses = _eventChannel
      .receiveBroadcastStream()
      .map(
        (event) => WatchStatus.fromMap(
          Map<Object?, Object?>.from(event as Map<Object?, Object?>),
        ),
      );

  Stream<WatchStatus> statuses() => _statuses;

  Future<WatchStatus> status() => _status('status');

  /// What the watch should show for today. The phone keeps it too, so the
  /// watch can ask for it while the app is closed.
  Future<void> showToday(WatchToday today) =>
      _invoke('showToday', today.toJson());

  /// Reps added on the watch that are not in the log yet, as far as the
  /// phone knows.
  Future<List<WatchEntry>> waitingEntries() async {
    try {
      final waiting = await _methodChannel.invokeListMethod<Object?>(
        'waitingEntries',
      );
      return [
        for (final entry in waiting ?? const <Object?>[])
          WatchEntry.fromJson(Map<String, dynamic>.from(entry! as Map)),
      ];
    } on MissingPluginException {
      return const [];
    } on PlatformException {
      return const [];
    }
  }

  /// These are in the log now, and can be let go of.
  Future<void> entriesKept(List<String> ids) => _invoke('entriesKept', ids);

  /// Someone signed out. Takes their day off the watch.
  Future<void> forget() => _invoke('forget', null);

  Future<WatchStatus> beginLiveWorkout({
    required String sessionId,
    required DateTime startedAt,
    required bool preferWatch,
  }) async {
    return _status(
      'beginLiveWorkout',
      <String, Object?>{
        'sessionId': sessionId,
        'startedAt': startedAt.toIso8601String(),
        'startedAtMillisecondsSinceEpoch': startedAt.millisecondsSinceEpoch,
        'preferWatch': preferWatch,
      },
    );
  }

  Future<void> sendLiveUpdate({
    required String sessionId,
    required int reps,
    required Duration elapsed,
    required String phase,
    required String trackingState,
    required bool isPaused,
    List<RepMark> marks = const [],
    int? target,
  }) async {
    await _invoke(
      'sendLiveUpdate',
      <String, Object?>{
        'sessionId': sessionId,
        'reps': reps,
        'marks': [
          for (final mark in marks.take(WatchToday.mostMarks))
            WatchToday.levelOf(mark),
        ],
        'target': target ?? 0,
        'elapsedSeconds': elapsed.inMilliseconds / 1000,
        'phase': phase,
        'trackingState': trackingState,
        'isPaused': isPaused,
      },
    );
  }

  Future<HealthKitWriteOwner> stopLiveWorkout({
    required String sessionId,
    required int reps,
    required Duration duration,
    required DateTime endedAt,
  }) async {
    try {
      final owner = await _methodChannel.invokeMethod<String>(
        'stopLiveWorkout',
        <String, Object?>{
          'sessionId': sessionId,
          'reps': reps,
          'durationSeconds': duration.inMilliseconds / 1000,
          'endedAt': endedAt.toIso8601String(),
          'endedAtMillisecondsSinceEpoch': endedAt.millisecondsSinceEpoch,
        },
      );
      return owner == 'watch'
          ? HealthKitWriteOwner.watch
          : HealthKitWriteOwner.phone;
    } on MissingPluginException {
      return HealthKitWriteOwner.phone;
    } on PlatformException {
      return HealthKitWriteOwner.phone;
    }
  }

  /// Keeps the workout the watch recorded. [reps] is the count as it was
  /// left on the phone, which may have been put right since the set ended.
  Future<HealthKitWriteOwner> commitStoppedWorkout({
    required String sessionId,
    required int reps,
    int? effortScore,
  }) async {
    try {
      final owner = await _methodChannel.invokeMethod<String>(
        'commitStoppedWorkout',
        <String, Object?>{
          'sessionId': sessionId,
          'reps': reps,
          'effortScore': effortScore,
        },
      );
      return owner == 'watch'
          ? HealthKitWriteOwner.watch
          : HealthKitWriteOwner.phone;
    } on MissingPluginException {
      return HealthKitWriteOwner.phone;
    } on PlatformException {
      return HealthKitWriteOwner.phone;
    }
  }

  Future<void> discardStoppedWorkout({required String sessionId}) async {
    await _invoke('discardStoppedWorkout', <String, Object?>{
      'sessionId': sessionId,
    });
  }

  Future<void> cancelLiveWorkout({required String sessionId}) async {
    await _invoke('cancelLiveWorkout', <String, Object?>{
      'sessionId': sessionId,
    });
  }

  Future<WatchStatus> _status(String method, [Object? arguments]) async {
    try {
      final result = await _methodChannel.invokeMapMethod<Object?, Object?>(
        method,
        arguments,
      );
      if (result == null) return const WatchStatus.unsupported();
      return WatchStatus.fromMap(result);
    } on MissingPluginException {
      return const WatchStatus.unsupported();
    } on PlatformException {
      return const WatchStatus.unsupported();
    }
  }

  Future<void> _invoke(String method, Object? arguments) async {
    try {
      await _methodChannel.invokeMethod<void>(method, arguments);
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }
}
