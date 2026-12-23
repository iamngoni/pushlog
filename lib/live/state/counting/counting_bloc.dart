//
//  pushlog
//  counting_bloc.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';
import 'dart:math' as math;

import 'package:bloc/bloc.dart';
import 'package:camera/camera.dart' show CameraController;
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pushlog/core/utils/ids.dart';
import 'package:pushlog/live/models/camera_problem.dart';
import 'package:pushlog/live/models/count_request.dart';
import 'package:pushlog/live/models/counting_step.dart';
import 'package:pushlog/live/models/face_rep_counter.dart';
import 'package:pushlog/live/models/face_tracking_snapshot.dart';
import 'package:pushlog/live/models/hold_step.dart';
import 'package:pushlog/live/models/hold_to_start.dart';
import 'package:pushlog/live/models/set_clock.dart';
import 'package:pushlog/live/services/face_tracking_service.dart';
import 'package:pushlog/platform/health/health_service.dart';
import 'package:pushlog/platform/phone/phone_service.dart';
import 'package:pushlog/platform/watch/watch_service.dart';
import 'package:pushlog/platform/watch/watch_state.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

part 'counting_bloc.freezed.dart';
part 'counting_event.dart';
part 'counting_state.dart';

/// Runs one set, from opening the camera to keeping it or throwing it away.
///
/// It does not write to the training log. The page hands the finished set to
/// the workout bloc, which owns that.
class CountingBloc extends Bloc<CountingEvent, CountingState> {
  CountingBloc({
    required CountRequest request,
    required FaceTrackingService camera,
    required WatchService watch,
    required HealthService health,
    required PhoneService phone,
    bool usesWatch = true,
    DateTime Function() clock = DateTime.now,
  }) : _request = request,
       _camera = camera,
       _watch = watch,
       _health = health,
       _phone = phone,
       _usesWatch = usesWatch,
       _now = clock,
       super(const CountingState()) {
    on<CountingOpened>(_onOpened);
    on<CountingPhoneTurned>(_onPhoneTurned);
    on<CountingTiltAccepted>(_onTiltAccepted);
    on<CountingFrameSeen>(_onFrameSeen);
    on<CountingWatchReported>(_onWatchReported);
    on<CountingTicked>(_onTicked);
    on<CountingMeasuredAgain>(_onMeasuredAgain);
    on<CountingByHandChosen>(_onByHandChosen);
    on<CountingRepsAdded>(_onRepsAdded);
    on<CountingPaused>(_onPaused);
    on<CountingResumed>(_onResumed);
    on<CountingEnded>(_onEnded);
    on<CountingCountFixed>(_onCountFixed);
    on<CountingEffortChosen>(_onEffortChosen);
    on<CountingSaved>(_onSaved);
    on<CountingDiscarded>(_onDiscarded);
  }

  /// The camera picture, for the page to draw. Null until it is open.
  CameraController? get preview => _camera.cameraController;

  /// A best found before there is a plan is not a workout anyone asked to
  /// have recorded.
  bool get _isRecorded => _request is! CountBaseline;

  Future<void> _onOpened(
    CountingOpened event,
    Emitter<CountingState> emit,
  ) async {
    emit(state.copyWith(step: CountingStep.opening, problem: null));
    unawaited(_phone.keepAwake(isOn: true));
    _flatness ??= _phone.flatness.listen(
      (isFlat) => add(CountingPhoneTurned(isFlat: isFlat)),
    );
    if (_isRecorded && _usesWatch && _watchReports == null) {
      unawaited(_openWatch());
    }

    _frames ??= _camera.snapshots.listen(
      (frame) => add(CountingFrameSeen(frame)),
    );
    final opened = await _camera.start();
    if (state.step != CountingStep.opening) return;
    emit(
      state.copyWith(
        step: CountingStep.position,
        problem: switch (opened.phase) {
          FaceTrackingPhase.permissionDenied => CameraProblem.denied,
          FaceTrackingPhase.unavailable => CameraProblem.missing,
          _ => null,
        },
      ),
    );
  }

  Future<void> _openWatch() async {
    final status = await _watch.status();
    if (isClosed) return;
    _isWatchReady = status.canUseForWorkout;
    _lastControl = status.controlSequence;
    if (!status.isSupported) return;
    _watchReports = _watch.statuses().listen(
      (status) => add(CountingWatchReported(status)),
      onError: (_) {},
    );
  }

  void _onPhoneTurned(CountingPhoneTurned event, Emitter<CountingState> emit) {
    if (_ignoresTilt) return;
    emit(state.copyWith(isFlat: event.isFlat));
  }

  void _onTiltAccepted(
    CountingTiltAccepted event,
    Emitter<CountingState> emit,
  ) {
    _ignoresTilt = true;
    emit(state.copyWith(isFlat: true));
  }

  void _onFrameSeen(CountingFrameSeen event, Emitter<CountingState> emit) {
    final frame = event.frame;
    switch (state.step) {
      case CountingStep.position:
        _watchThemGetReady(frame, emit);
      case CountingStep.counting when state.isByCamera:
        _countFrom(frame, emit);
      case _:
        break;
    }
  }

  void _watchThemGetReady(
    FaceTrackingSnapshot frame,
    Emitter<CountingState> emit,
  ) {
    if (!frame.isRunning) return;
    final step = _hold.update(
      now: _now(),
      isReady: frame.phase == FaceTrackingPhase.ready && frame.hasFace,
      isFlat: state.isFlat ?? true,
      closeness: frame.closeness,
    );
    if (step == HoldStep.measureAgain) _camera.recalibrate();
    if (step == HoldStep.start) {
      _camera.beginCounting();
      _begin(emit, isByCamera: true);
      return;
    }
    emit(
      state.copyWith(
        hold: _hold.progress,
        hasFace: frame.hasFace,
        isTooClose: frame.issue == FaceRepIssue.tooClose,
      ),
    );
  }

  void _countFrom(FaceTrackingSnapshot frame, Emitter<CountingState> emit) {
    // Picking the phone up brings a face close and takes it away again,
    // which is what a rep looks like.
    if (state.isFlat == false && !frame.isPaused) {
      if (frame.reps > state.reps) _camera.dropLastRep();
      return;
    }
    if (frame.hasFace || frame.isDown) _lastSeen = _now();
    final isNewRep = frame.reps > state.reps;
    emit(
      state.copyWith(
        marks: frame.marks,
        closeness: frame.hasFace
            ? frame.closeness ?? state.closeness
            : state.closeness,
        isDown: frame.isDown,
        wasTooShallow:
            frame.isMissedRep ||
            (state.wasTooShallow && !isNewRep && !frame.isDown),
        isFaceLost: state.isFaceLost && !frame.hasFace,
        isPaused: frame.isPaused,
      ),
    );
    if (isNewRep) _tellWatch();
  }

  void _onTicked(CountingTicked event, Emitter<CountingState> emit) {
    if (state.step != CountingStep.counting) return;
    final now = _now();
    final lastSeen = _lastSeen;
    emit(
      state.copyWith(
        elapsed: _clock.elapsed(now),
        isFaceLost:
            state.isByCamera &&
            !state.isPaused &&
            lastSeen != null &&
            now.difference(lastSeen) >= lostAfter,
      ),
    );
    _tellWatch();
  }

  void _begin(Emitter<CountingState> emit, {required bool isByCamera}) {
    final now = _now();
    _clock.start(now);
    _lastSeen = now;
    _hold.reset();
    final sessionId = newId();
    emit(
      state.copyWith(
        step: CountingStep.counting,
        isByCamera: isByCamera,
        problem: null,
        hold: 0,
        marks: const [],
        closeness: 1,
        isDown: false,
        wasTooShallow: false,
        isFaceLost: false,
        isPaused: false,
        elapsed: Duration.zero,
        heartRate: null,
        calories: null,
        effort: null,
        sessionId: sessionId,
      ),
    );
    _ticker?.cancel();
    _ticker = Timer.periodic(
      const Duration(milliseconds: 500),
      (_) => add(const CountingTicked()),
    );
    if (_isRecorded) {
      unawaited(_beginOnWatch(sessionId: sessionId, startedAt: now));
    }
  }

  Future<void> _beginOnWatch({
    required String sessionId,
    required DateTime startedAt,
  }) async {
    final status = await _watch.beginLiveWorkout(
      sessionId: sessionId,
      startedAt: startedAt,
      preferWatch: _isWatchReady,
    );
    _lastControl = math.max(_lastControl, status.controlSequence);
  }

  void _tellWatch() {
    final sessionId = state.sessionId;
    if (sessionId == null || !_isRecorded) return;
    unawaited(
      _watch.sendLiveUpdate(
        sessionId: sessionId,
        reps: state.reps,
        elapsed: state.elapsed,
        // The words the watch app already understands.
        phase: 'TRACKING',
        trackingState: state.isByCamera
            ? _camera.snapshot.phase.name.toUpperCase()
            : 'MANUAL',
        isPaused: state.isPaused,
        marks: state.marks,
        target: _request.target,
      ),
    );
  }

  void _onWatchReported(
    CountingWatchReported event,
    Emitter<CountingState> emit,
  ) {
    final status = event.status;
    _isWatchReady = status.canUseForWorkout;
    final isNewControl = status.controlSequence > _lastControl;
    _lastControl = math.max(_lastControl, status.controlSequence);
    // Every report repeats what was last chosen on the watch. Only a new
    // choice may replace one made on the phone.
    final isNewEffort = status.effortScore != _watchEffort;
    _watchEffort = status.effortScore;

    final isLive =
        state.step == CountingStep.counting ||
        state.step == CountingStep.review;
    if (isLive) {
      emit(
        state.copyWith(
          heartRate: status.currentHeartRate > 0
              ? status.currentHeartRate.round()
              : state.heartRate,
          calories: status.activeCalories > 0
              ? status.activeCalories
              : state.calories,
          effort: isNewEffort
              ? status.effortScore ?? state.effort
              : state.effort,
        ),
      );
    }
    if (!isNewControl) return;
    if (state.step == CountingStep.review) {
      if (status.controlAction == 'save') {
        emit(state.copyWith(isSaveAsked: true));
      }
      return;
    }
    if (state.step != CountingStep.counting) return;
    switch (status.controlAction) {
      case 'pause':
        add(const CountingPaused());
      case 'resume':
        add(const CountingResumed());
      case 'end':
        add(const CountingEnded());
      case 'addReps' when status.controlValue > 0:
        add(CountingRepsAdded(status.controlValue));
    }
  }

  void _onMeasuredAgain(
    CountingMeasuredAgain event,
    Emitter<CountingState> emit,
  ) {
    _hold.reset();
    _camera.recalibrate();
    emit(state.copyWith(hold: 0));
  }

  Future<void> _onByHandChosen(
    CountingByHandChosen event,
    Emitter<CountingState> emit,
  ) async {
    if (state.step != CountingStep.position &&
        state.step != CountingStep.opening) {
      return;
    }
    _begin(emit, isByCamera: false);
    await _closeCamera();
  }

  void _onRepsAdded(CountingRepsAdded event, Emitter<CountingState> emit) {
    if (state.step != CountingStep.counting || event.reps <= 0) return;
    if (state.isByCamera) {
      // The counter keeps the list, so the next frame does not undo this.
      _camera.addManualReps(event.reps);
      return;
    }
    if (state.isPaused) return;
    emit(
      state.copyWith(
        marks: [
          ...state.marks,
          for (var rep = 0; rep < event.reps; rep++) RepMark.byHand,
        ],
      ),
    );
    _tellWatch();
  }

  void _onPaused(CountingPaused event, Emitter<CountingState> emit) {
    if (state.step != CountingStep.counting || state.isPaused) return;
    final now = _now();
    _clock.pause(now);
    if (state.isByCamera) _camera.pause();
    emit(
      state.copyWith(
        isPaused: true,
        isFaceLost: false,
        elapsed: _clock.elapsed(now),
      ),
    );
    _tellWatch();
  }

  void _onResumed(CountingResumed event, Emitter<CountingState> emit) {
    if (state.step != CountingStep.counting || !state.isPaused) return;
    final now = _now();
    _clock.resume(now);
    _lastSeen = now;
    if (state.isByCamera) _camera.resume();
    emit(state.copyWith(isPaused: false));
    _tellWatch();
  }

  Future<void> _onEnded(
    CountingEnded event,
    Emitter<CountingState> emit,
  ) async {
    if (state.step != CountingStep.counting || _isEnding) return;
    _isEnding = true;
    final now = _now();
    final elapsed = _clock.elapsed(now);
    _ticker?.cancel();
    if (state.isByCamera) await _closeCamera();

    final sessionId = state.sessionId;
    if (state.reps == 0) {
      // Nothing to keep, and nothing worth asking about.
      if (sessionId != null && _isRecorded) {
        await _watch.cancelLiveWorkout(sessionId: sessionId);
      }
      emit(state.copyWith(step: CountingStep.dropped));
      return;
    }
    // On to the review straight away. The watch can take a second or two to
    // answer, and there is nothing on the page that depends on it.
    emit(
      state.copyWith(
        step: CountingStep.review,
        isPaused: false,
        isFaceLost: false,
        isDown: false,
        elapsed: elapsed,
        endedAt: now,
      ),
    );
    if (sessionId != null && _isRecorded) {
      _stopped = _watch.stopLiveWorkout(
        sessionId: sessionId,
        reps: state.reps,
        duration: elapsed,
        endedAt: now,
      );
      await _stopped;
    }
  }

  void _onCountFixed(CountingCountFixed event, Emitter<CountingState> emit) {
    if (state.step != CountingStep.review || event.reps < 1) return;
    final marks = state.marks;
    emit(
      state.copyWith(
        marks: event.reps <= marks.length
            ? marks.sublist(0, event.reps)
            : [
                ...marks,
                for (var rep = marks.length; rep < event.reps; rep++)
                  RepMark.byHand,
              ],
      ),
    );
  }

  void _onEffortChosen(
    CountingEffortChosen event,
    Emitter<CountingState> emit,
  ) {
    emit(state.copyWith(effort: event.effort.clamp(1, 10)));
  }

  Future<void> _onSaved(
    CountingSaved event,
    Emitter<CountingState> emit,
  ) async {
    final sessionId = state.sessionId;
    if (state.step != CountingStep.review ||
        state.isSaving ||
        sessionId == null) {
      return;
    }
    emit(state.copyWith(isSaving: true));

    var owner = await _stopped ?? HealthKitWriteOwner.phone;
    if (owner == HealthKitWriteOwner.watch) {
      if (event.isHealthOn) {
        owner = await _watch.commitStoppedWorkout(
          sessionId: sessionId,
          reps: state.reps,
          effortScore: state.effort,
        );
      } else {
        // The watch had to record to read a pulse. It does not have to keep
        // it.
        await _watch.discardStoppedWorkout(sessionId: sessionId);
      }
    }

    var isExported = true;
    if (event.isHealthOn && owner == HealthKitWriteOwner.phone) {
      isExported = await _health.saveLiveSession(
        reps: state.reps,
        duration: state.elapsed,
        manualAdjustments: state.repsByHand,
        endedAt: state.endedAt ?? _now(),
        externalId: sessionId,
        effortScore: state.effort,
      );
    }
    emit(
      state.copyWith(
        step: CountingStep.saved,
        isSaving: false,
        isHealthExportFailed: !isExported,
        isInHealth: event.isHealthOn && isExported,
      ),
    );
  }

  Future<void> _onDiscarded(
    CountingDiscarded event,
    Emitter<CountingState> emit,
  ) async {
    if (state.step == CountingStep.saved ||
        state.step == CountingStep.dropped ||
        state.isSaving) {
      return;
    }
    final wasStopped = _stopped != null;
    final sessionId = state.sessionId;
    emit(state.copyWith(step: CountingStep.dropped));
    if (sessionId == null || !_isRecorded) return;
    if (wasStopped) {
      await _watch.discardStoppedWorkout(sessionId: sessionId);
    } else {
      await _watch.cancelLiveWorkout(sessionId: sessionId);
    }
  }

  Future<void> _closeCamera() async {
    await _frames?.cancel();
    _frames = null;
    await _camera.stop();
  }

  @override
  Future<void> close() async {
    _ticker?.cancel();
    final sessionId = state.sessionId;
    final isUnfinished = state.step == CountingStep.counting;
    unawaited(_phone.keepAwake(isOn: false));
    await _flatness?.cancel();
    await _watchReports?.cancel();
    await _closeCamera();
    if (isUnfinished && sessionId != null && _isRecorded) {
      await _watch.cancelLiveWorkout(sessionId: sessionId);
    }
    return super.close();
  }

  final CountRequest _request;
  final FaceTrackingService _camera;
  final WatchService _watch;
  final HealthService _health;
  final PhoneService _phone;
  final bool _usesWatch;
  final DateTime Function() _now;

  final HoldToStart _hold = HoldToStart();
  final SetClock _clock = SetClock();

  StreamSubscription<FaceTrackingSnapshot>? _frames;
  StreamSubscription<bool>? _flatness;
  StreamSubscription<WatchStatus>? _watchReports;
  Timer? _ticker;

  bool _ignoresTilt = false;
  bool _isWatchReady = false;
  bool _isEnding = false;
  int _lastControl = 0;
  int? _watchEffort;
  DateTime? _lastSeen;

  /// Who ended up holding the workout for the health app, once the set has
  /// stopped.
  Future<HealthKitWriteOwner>? _stopped;

  /// A face can leave the picture for a moment at the bottom of a deep rep,
  /// where it is too close to fit. Longer than this and they have moved.
  static const Duration lostAfter = Duration(seconds: 3);
}
