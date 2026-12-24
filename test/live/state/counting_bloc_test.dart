//
//  pushlog
//  counting_bloc_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:glados/glados.dart';
import 'package:mocktail/mocktail.dart' hide any;
import 'package:mocktail/mocktail.dart' as mocktail show any;
import 'package:pushlog/live/models/camera_problem.dart';
import 'package:pushlog/live/models/count_request.dart';
import 'package:pushlog/live/models/counting_step.dart';
import 'package:pushlog/live/models/face_rep_counter.dart';
import 'package:pushlog/live/models/face_tracking_snapshot.dart';
import 'package:pushlog/live/state/counting/counting_bloc.dart';
import 'package:pushlog/platform/health/health_service.dart';
import 'package:pushlog/platform/phone/phone_service.dart';
import 'package:pushlog/platform/watch/watch_service.dart';
import 'package:pushlog/platform/watch/watch_state.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

import '../../support/fake_camera.dart';

class _MockWatch extends Mock implements WatchService {}

class _MockHealth extends Mock implements HealthService {}

class _MockPhone extends Mock implements PhoneService {}

void main() {
  late FakeCamera camera;
  late _MockWatch watch;
  late _MockHealth health;
  late _MockPhone phone;
  late StreamController<bool> tilt;
  late StreamController<WatchStatus> reports;
  late DateTime now;
  late CountingBloc bloc;

  WatchStatus report({
    int control = 0,
    String action = '',
    int value = 0,
    int? effort,
    double heartRate = 0,
    bool isPaired = true,
  }) => WatchStatus(
    isSupported: true,
    isPaired: isPaired,
    isAppInstalled: isPaired,
    isReachable: isPaired,
    statusLabel: '',
    controlSequence: control,
    controlAction: action,
    controlValue: value,
    effortScore: effort,
    currentHeartRate: heartRate,
  );

  void prepare() {
    now = DateTime(2026, 12, 23, 7);
    camera = FakeCamera();
    watch = _MockWatch();
    health = _MockHealth();
    phone = _MockPhone();
    tilt = StreamController.broadcast();
    reports = StreamController.broadcast();

    when(() => phone.flatness).thenAnswer((_) => tilt.stream);
    when(
      () => phone.keepAwake(isOn: mocktail.any(named: 'isOn')),
    ).thenAnswer((_) async {});
    when(watch.status).thenAnswer((_) async => report(isPaired: false));
    when(watch.statuses).thenAnswer((_) => reports.stream);
    when(
      () => watch.beginLiveWorkout(
        sessionId: mocktail.any(named: 'sessionId'),
        startedAt: mocktail.any(named: 'startedAt'),
        preferWatch: mocktail.any(named: 'preferWatch'),
      ),
    ).thenAnswer((_) async => report());
    when(
      () => watch.sendLiveUpdate(
        sessionId: mocktail.any(named: 'sessionId'),
        reps: mocktail.any(named: 'reps'),
        elapsed: mocktail.any(named: 'elapsed'),
        phase: mocktail.any(named: 'phase'),
        trackingState: mocktail.any(named: 'trackingState'),
        isPaused: mocktail.any(named: 'isPaused'),
        marks: mocktail.any(named: 'marks'),
        target: mocktail.any(named: 'target'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => watch.stopLiveWorkout(
        sessionId: mocktail.any(named: 'sessionId'),
        reps: mocktail.any(named: 'reps'),
        duration: mocktail.any(named: 'duration'),
        endedAt: mocktail.any(named: 'endedAt'),
      ),
    ).thenAnswer((_) async => HealthKitWriteOwner.phone);
    when(
      () => watch.commitStoppedWorkout(
        sessionId: mocktail.any(named: 'sessionId'),
        reps: mocktail.any(named: 'reps'),
        effortScore: mocktail.any(named: 'effortScore'),
      ),
    ).thenAnswer((_) async => HealthKitWriteOwner.watch);
    when(
      () => watch.discardStoppedWorkout(
        sessionId: mocktail.any(named: 'sessionId'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => watch.cancelLiveWorkout(
        sessionId: mocktail.any(named: 'sessionId'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => health.saveLiveSession(
        reps: mocktail.any(named: 'reps'),
        duration: mocktail.any(named: 'duration'),
        manualAdjustments: mocktail.any(named: 'manualAdjustments'),
        endedAt: mocktail.any(named: 'endedAt'),
        externalId: mocktail.any(named: 'externalId'),
        effortScore: mocktail.any(named: 'effortScore'),
      ),
    ).thenAnswer((_) async => true);
  }

  Future<void> send(CountingEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  Future<void> open([
    CountRequest request = const CountRequest.set(number: 3, target: 10),
  ]) async {
    bloc = CountingBloc(
      request: request,
      camera: camera,
      watch: watch,
      health: health,
      phone: phone,
      clock: () => now,
    );
    await send(const CountingEvent.opened());
  }

  /// Someone at the top, arms straight, for [time].
  Future<void> holdStill(Duration time) async {
    if (bloc.state.step != CountingStep.position) return;
    for (var held = Duration.zero; held <= time;) {
      camera.see(
        const FaceTrackingSnapshot(
          phase: FaceTrackingPhase.ready,
          closeness: 1,
        ),
      );
      await pumpEventQueue(times: 4);
      if (bloc.state.step == CountingStep.counting) return;
      now = now.add(const Duration(milliseconds: 200));
      held += const Duration(milliseconds: 200);
    }
  }

  Future<void> countReps(int reps) async {
    for (var rep = 0; rep < reps; rep++) {
      now = now.add(const Duration(seconds: 3));
      camera.doRep();
      await pumpEventQueue(times: 4);
    }
  }

  setUpAll(() {
    registerFallbackValue(DateTime(2026));
    registerFallbackValue(Duration.zero);
  });
  setUp(prepare);
  tearDown(() => bloc.close());

  group('getting into position', () {
    test('starts by itself, without a hand off the floor', () async {
      await open();
      expect(bloc.state.step, CountingStep.position);

      await holdStill(const Duration(seconds: 2));
      expect(bloc.state.step, CountingStep.position);
      expect(bloc.state.hold, greaterThan(0.8));

      await holdStill(const Duration(seconds: 1));
      expect(bloc.state.step, CountingStep.counting);
      expect(bloc.state.isByCamera, isTrue);
    });

    test('waits for the phone to lie flat, unless told not to', () async {
      await open();
      tilt.add(false);
      await pumpEventQueue();
      await holdStill(const Duration(seconds: 5));
      expect(bloc.state.step, CountingStep.position);
      expect(bloc.state.isFlat, isFalse);
      expect(camera.timesMeasured, greaterThan(0));

      await send(const CountingEvent.tiltAccepted());
      await holdStill(const Duration(seconds: 3));
      expect(bloc.state.step, CountingStep.counting);
    });

    test('says why there is no picture', () async {
      camera.opensAs = FaceTrackingPhase.permissionDenied;
      await open();
      expect(bloc.state.problem, CameraProblem.denied);

      await bloc.close();
      camera.opensAs = FaceTrackingPhase.unavailable;
      await open();
      expect(bloc.state.problem, CameraProblem.missing);
    });

    test('the screen stays on until the page closes', () async {
      await open();
      verify(() => phone.keepAwake(isOn: true)).called(1);
      await bloc.close();
      verify(() => phone.keepAwake(isOn: false)).called(1);
      expect(camera.isOpen, isFalse);
    });
  });

  group('counting', () {
    setUp(() async {
      await open();
      await holdStill(const Duration(seconds: 3));
    });

    test('keeps how deep every rep went', () async {
      await countReps(3);
      expect(
        bloc.state.marks,
        List.filled(3, RepMark.measured(depth: 90)),
      );
    });

    test('picking the phone up is not a rep', () async {
      await countReps(2);
      tilt.add(false);
      await pumpEventQueue();
      camera.doRep();
      await pumpEventQueue();
      expect(bloc.state.reps, 2);
      expect(camera.snapshot.reps, 2);

      tilt.add(true);
      await pumpEventQueue();
      await countReps(1);
      expect(bloc.state.reps, 3);
    });

    test('notices when nobody has been there for three seconds', () async {
      camera.see(camera.snapshot.copyWith(issue: FaceRepIssue.notVisible));
      now = now.add(const Duration(seconds: 2));
      await send(const CountingEvent.ticked());
      expect(bloc.state.isFaceLost, isFalse);

      now = now.add(const Duration(seconds: 1));
      await send(const CountingEvent.ticked());
      expect(bloc.state.isFaceLost, isTrue);

      camera.see(camera.snapshot.copyWith(issue: FaceRepIssue.none));
      await pumpEventQueue();
      expect(bloc.state.isFaceLost, isFalse);
    });

    test('pausing stops the clock', () async {
      await countReps(1);
      await send(const CountingEvent.paused());
      expect(bloc.state.isPaused, isTrue);
      final elapsed = bloc.state.elapsed;

      now = now.add(const Duration(minutes: 1));
      await send(const CountingEvent.ticked());
      expect(bloc.state.elapsed, elapsed);
      expect(bloc.state.isFaceLost, isFalse);

      await send(const CountingEvent.resumed());
      now = now.add(const Duration(seconds: 5));
      await send(const CountingEvent.ticked());
      expect(bloc.state.elapsed, elapsed + const Duration(seconds: 5));
    });

    test('ending with nothing done leaves nothing behind', () async {
      await send(const CountingEvent.ended());
      expect(bloc.state.step, CountingStep.dropped);
      verify(
        () => watch.cancelLiveWorkout(
          sessionId: mocktail.any(named: 'sessionId'),
        ),
      ).called(1);
    });
  });

  test('counting by hand needs no camera', () async {
    await open();
    await send(const CountingEvent.byHandChosen());
    expect(bloc.state.step, CountingStep.counting);
    expect(bloc.state.isByCamera, isFalse);
    expect(camera.isOpen, isFalse);

    await send(const CountingEvent.repsAdded(1));
    await send(const CountingEvent.repsAdded(1));
    expect(bloc.state.marks, [RepMark.byHand, RepMark.byHand]);

    // A paused set does not move when the screen is brushed.
    await send(const CountingEvent.paused());
    await send(const CountingEvent.repsAdded(1));
    expect(bloc.state.reps, 2);
  });

  group('checking the set', () {
    Future<void> finish(int reps) async {
      await open();
      await holdStill(const Duration(seconds: 3));
      await countReps(reps);
      await send(const CountingEvent.ended());
      expect(bloc.state.step, CountingStep.review);
    }

    test('fixing the count keeps the reps that were seen', () async {
      await finish(3);
      await send(const CountingEvent.countFixed(5));
      expect(bloc.state.repsByHand, 2);
      await send(const CountingEvent.countFixed(2));
      expect(bloc.state.marks, List.filled(2, RepMark.measured(depth: 90)));
      await send(const CountingEvent.countFixed(0));
      expect(bloc.state.reps, 2);
    });

    test('the phone writes it to the health app', () async {
      await finish(3);
      await send(const CountingEvent.effortChosen(7));
      await send(const CountingEvent.saved(isHealthOn: true));

      expect(bloc.state.step, CountingStep.saved);
      expect(bloc.state.isInHealth, isTrue);
      verify(
        () => health.saveLiveSession(
          reps: 3,
          duration: const Duration(seconds: 9),
          manualAdjustments: 0,
          endedAt: now,
          externalId: bloc.state.sessionId!,
          effortScore: 7,
        ),
      ).called(1);
    });

    test('does not say it is there when it was refused', () async {
      when(
        () => health.saveLiveSession(
          reps: mocktail.any(named: 'reps'),
          duration: mocktail.any(named: 'duration'),
          manualAdjustments: mocktail.any(named: 'manualAdjustments'),
          endedAt: mocktail.any(named: 'endedAt'),
          externalId: mocktail.any(named: 'externalId'),
          effortScore: mocktail.any(named: 'effortScore'),
        ),
      ).thenAnswer((_) async => false);
      await finish(3);
      await send(const CountingEvent.saved(isHealthOn: true));
      expect(bloc.state.step, CountingStep.saved);
      expect(bloc.state.isHealthExportFailed, isTrue);
      expect(bloc.state.isInHealth, isFalse);
    });

    test('nothing reaches the health app when that is off', () async {
      await finish(3);
      await send(const CountingEvent.saved(isHealthOn: false));
      expect(bloc.state.isInHealth, isFalse);
      verifyZeroInteractions(health);
    });

    group('with a watch', () {
      setUp(() {
        when(watch.status).thenAnswer((_) async => report());
        when(
          () => watch.stopLiveWorkout(
            sessionId: mocktail.any(named: 'sessionId'),
            reps: mocktail.any(named: 'reps'),
            duration: mocktail.any(named: 'duration'),
            endedAt: mocktail.any(named: 'endedAt'),
          ),
        ).thenAnswer((_) async => HealthKitWriteOwner.watch);
      });

      test('the watch writes it, with the count put right', () async {
        await finish(3);
        await send(const CountingEvent.countFixed(4));
        await send(const CountingEvent.saved(isHealthOn: true));
        verify(
          () => watch.commitStoppedWorkout(
            sessionId: bloc.state.sessionId!,
            reps: 4,
          ),
        ).called(1);
        verifyZeroInteractions(health);
        expect(bloc.state.isInHealth, isTrue);
      });

      test('the watch throws it away when health is off', () async {
        await finish(3);
        await send(const CountingEvent.saved(isHealthOn: false));
        verify(
          () => watch.discardStoppedWorkout(sessionId: bloc.state.sessionId!),
        ).called(1);
      });

      test('discarding here discards there', () async {
        await finish(3);
        await send(const CountingEvent.discarded());
        expect(bloc.state.step, CountingStep.dropped);
        verify(
          () => watch.discardStoppedWorkout(sessionId: bloc.state.sessionId!),
        ).called(1);
      });

      test('done on the watch means save', () async {
        await finish(3);
        reports.add(report(control: 1, action: 'save', effort: 8));
        await pumpEventQueue();
        expect(bloc.state.effort, 8);
        expect(bloc.state.isSaveAsked, isTrue);
      });

      test('the last choice of effort wins, wherever it was made', () async {
        await finish(3);
        reports.add(report(effort: 5));
        await pumpEventQueue();
        expect(bloc.state.effort, 5);

        await send(const CountingEvent.effortChosen(9));
        // The watch goes on reporting its own last choice with each beat.
        reports.add(report(effort: 5, heartRate: 120));
        await pumpEventQueue();
        expect(bloc.state.effort, 9);
        expect(bloc.state.heartRate, 120);

        reports.add(report(effort: 6));
        await pumpEventQueue();
        expect(bloc.state.effort, 6);
      });
    });
  });

  test('buttons on the watch work the set, each press once', () async {
    when(watch.status).thenAnswer((_) async => report());
    await open();
    await holdStill(const Duration(seconds: 3));

    reports
      ..add(report(control: 1, action: 'addReps', value: 1))
      ..add(report(control: 1, action: 'addReps', value: 1, heartRate: 118));
    await pumpEventQueue();
    expect(bloc.state.reps, 1);
    expect(bloc.state.heartRate, 118);

    reports.add(report(control: 2, action: 'pause'));
    await pumpEventQueue();
    expect(bloc.state.isPaused, isTrue);
    reports.add(report(control: 3, action: 'resume'));
    await pumpEventQueue();
    expect(bloc.state.isPaused, isFalse);
    reports.add(report(control: 4, action: 'end'));
    await pumpEventQueue();
    expect(bloc.state.step, CountingStep.review);
  });

  test('finding a best leaves the watch and the health app alone', () async {
    await open(const CountRequest.baseline());
    await holdStill(const Duration(seconds: 3));
    await countReps(2);
    await send(const CountingEvent.ended());
    expect(bloc.state.step, CountingStep.review);
    await bloc.close();
    verifyZeroInteractions(watch);
    verifyZeroInteractions(health);
  });

  test('walking away in the middle stops the watch too', () async {
    await open();
    await holdStill(const Duration(seconds: 3));
    await countReps(2);
    final sessionId = bloc.state.sessionId!;
    await bloc.close();
    verify(() => watch.cancelLiveWorkout(sessionId: sessionId)).called(1);
  });

  // Noses press buttons, dogs walk past cameras, watches send things late.
  Glados(any.listWithLengthInRange(1, 40, any.intInRange(0, 14))).test(
    'no order of taps, reps and messages breaks a set',
    (moves) async {
      prepare();
      await open();
      final steps = <CountingStep>[bloc.state.step];
      final watching = bloc.stream.listen((state) {
        if (state.step != steps.last) steps.add(state.step);
      });
      var control = 0;
      for (final move in moves) {
        now = now.add(const Duration(milliseconds: 700));
        final before = bloc.state;
        switch (move) {
          case 0 || 1:
            await holdStill(const Duration(milliseconds: 2400));
          case 2 || 3 || 4 when camera.isOpen:
            camera.doRep();
          case 5:
            bloc.add(const CountingEvent.paused());
          case 6:
            bloc.add(const CountingEvent.resumed());
          case 7:
            bloc.add(const CountingEvent.repsAdded(1));
          case 8:
            bloc.add(const CountingEvent.ticked());
          case 9:
            tilt.add(control.isEven);
          case 10:
            reports.add(
              report(control: ++control, action: 'addReps', value: 1),
            );
          case 11:
            bloc.add(const CountingEvent.countFixed(4));
          case 12 when before.reps > 3:
            bloc.add(const CountingEvent.ended());
          case 13 when before.step == CountingStep.review:
            bloc.add(const CountingEvent.saved(isHealthOn: true));
        }
        await pumpEventQueue(times: 6);
        final after = bloc.state;
        expect(after.elapsed.isNegative, isFalse);
        expect(after.hold, inInclusiveRange(0, 1));
        if (before.step == CountingStep.counting &&
            after.step == CountingStep.counting &&
            before.isPaused == after.isPaused) {
          expect(after.reps, greaterThanOrEqualTo(before.reps));
          expect(after.elapsed, greaterThanOrEqualTo(before.elapsed));
        }
        if (after.step == CountingStep.review ||
            after.step == CountingStep.saved) {
          expect(after.reps, greaterThan(0));
          expect(after.endedAt, isNotNull);
          expect(camera.isOpen, isFalse);
        }
      }
      // It only ever goes forwards, and never skips the check at the end.
      expect(steps, [...steps]..sort((a, b) => a.index.compareTo(b.index)));
      if (steps.contains(CountingStep.saved)) {
        expect(steps, contains(CountingStep.review));
      }
      await watching.cancel();
      await bloc.close();
    },
  );
}
