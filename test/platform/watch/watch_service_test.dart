import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushlog/platform/watch/watch_service.dart';
import 'package:pushlog/platform/watch/watch_state.dart';
import 'package:pushlog/platform/watch/watch_today.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(WatchService.channelName);
  final service = WatchService();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  test('missing native channel reports iPhone-only status', () async {
    final status = await service.status();

    expect(status.isSupported, isFalse);
    expect(status.canUseForWorkout, isFalse);
    expect(status.statusLabel, 'IPHONE ONLY');
  });

  test('maps watch availability payload', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'status');
      return <String, Object?>{
        'isSupported': true,
        'isPaired': true,
        'isAppInstalled': true,
        'isReachable': false,
        'statusLabel': 'WATCH READY',
        'currentHeartRate': 88.5,
        'activeCalories': 14.25,
        'effortScore': 7,
        'controlAction': 'pause',
        'controlValue': 0,
        'controlSequence': 7,
      };
    });

    final status = await service.status();

    expect(status.canUseForWorkout, isTrue);
    expect(status.statusLabel, 'WATCH READY');
    expect(status.currentHeartRate, 88.5);
    expect(status.activeCalories, 14.25);
    expect(status.effortScore, 7);
    expect(status.controlAction, 'pause');
    expect(status.controlSequence, 7);
  });

  test('sends live workout start payload', () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return <String, Object?>{
        'isSupported': true,
        'isPaired': true,
        'isAppInstalled': true,
        'isReachable': true,
        'statusLabel': 'WATCH REQUESTED',
      };
    });

    final startedAt = DateTime.utc(2026);
    final status = await service.beginLiveWorkout(
      sessionId: 'session-1',
      startedAt: startedAt,
      preferWatch: true,
    );

    expect(status.statusLabel, 'WATCH REQUESTED');
    expect(calls.single.method, 'beginLiveWorkout');
    expect(calls.single.arguments, {
      'sessionId': 'session-1',
      'startedAt': startedAt.toIso8601String(),
      'startedAtMillisecondsSinceEpoch': startedAt.millisecondsSinceEpoch,
      'preferWatch': true,
    });
  });

  test('maps stop owner to watch', () async {
    messenger.setMockMethodCallHandler(channel, (call) async => 'watch');

    final owner = await service.stopLiveWorkout(
      sessionId: 'session-1',
      reps: 10,
      duration: const Duration(minutes: 1),
      endedAt: DateTime.utc(2026),
    );

    expect(owner, HealthKitWriteOwner.watch);
  });

  test('sends effort when committing a stopped watch workout', () async {
    MethodCall? captured;
    messenger.setMockMethodCallHandler(channel, (call) async {
      captured = call;
      return 'watch';
    });

    final owner = await service.commitStoppedWorkout(
      sessionId: 'session-1',
      reps: 12,
      effortScore: 8,
    );

    expect(owner, HealthKitWriteOwner.watch);
    expect(captured?.method, 'commitStoppedWorkout');
    expect(captured?.arguments, {
      'sessionId': 'session-1',
      'reps': 12,
      'effortScore': 8,
    });
  });

  test(
    'a live set carries a mark for each rep, and where it is going',
    () async {
      MethodCall? captured;
      messenger.setMockMethodCallHandler(channel, (call) async {
        captured = call;
        return null;
      });

      await service.sendLiveUpdate(
        sessionId: 'session-1',
        reps: 3,
        elapsed: const Duration(milliseconds: 9500),
        phase: 'TRACKING',
        trackingState: 'READY',
        isPaused: false,
        marks: [RepMark.measured(depth: 93), RepMark.counted, RepMark.byHand],
        target: 14,
      );

      expect(captured?.arguments, {
        'sessionId': 'session-1',
        'reps': 3,
        'marks': [93, 1, 0],
        'target': 14,
        'elapsedSeconds': 9.5,
        'phase': 'TRACKING',
        'trackingState': 'READY',
        'isPaused': false,
      });
    },
  );

  test('reads the reps waiting to be collected', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'waitingEntries');
      return [
        {'id': 'watch-1', 'reps': 10, 'at': 1798000000000, 'owner': 'alex'},
        {'id': 'watch-2', 'reps': 1, 'at': 1798000000500},
      ];
    });

    final waiting = await service.waitingEntries();

    expect(waiting.map((entry) => entry.reps), [10, 1]);
    expect(waiting.last.owner, isNull);
  });

  test('a phone with no watch is not a problem', () async {
    expect(await service.waitingEntries(), isEmpty);
    await service.showToday(
      const WatchToday(owner: 'alex', day: '2026-12-23', reps: 0),
    );
    await service.entriesKept(const ['watch-1']);
    await service.forget();
    expect(
      await service.commitStoppedWorkout(sessionId: 'session-1', reps: 1),
      HealthKitWriteOwner.phone,
    );
  });
}
