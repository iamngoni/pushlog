import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pushlog/core/models/data/application_error.dart';
import 'package:pushlog/core/services/reminder_service.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/training/models/plan_draft.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';
import 'package:pushlog/workout/models/data/workout_snapshot.dart';
import 'package:pushlog/workout/models/repos/abs/workout_repository.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

class _MockWorkoutRepository extends Mock implements WorkoutRepository {}

class _MockReminderService extends Mock implements ReminderService {}

void main() {
  late WorkoutRepository repository;
  late ReminderService reminderService;

  final today = DateTime.now();
  final todayKey = dayKeyOf(today);
  final syncedAt = DateTime(2026, 7, 1, 8, 30);
  final storedError = ApplicationError.storageError('disk full');

  final existingSession = WorkoutSession(
    id: 'session-1',
    date: today,
    reps: 10,
    source: WorkoutSource.manual,
  );

  WorkoutBloc buildBloc() => WorkoutBloc(
    repository: repository,
    reminderService: reminderService,
  );

  WorkoutLoaded loadedState({
    Map<String, int>? dayTotals,
    List<WorkoutSession>? sessions,
    PendingUndo? pendingUndo,
  }) => WorkoutLoaded(
    dayTotals: dayTotals ?? const {},
    sessions: sessions ?? const [],
    preferences: const WorkoutPreferences(),
    pendingUndo: pendingUndo,
  );

  void stubSaveSuccess() {
    when(() => repository.saveSnapshot(any())).thenAnswer(
      (invocation) async => right(
        (invocation.positionalArguments.first as WorkoutSnapshot).copyWith(
          lastSyncedAt: syncedAt,
        ),
      ),
    );
  }

  setUpAll(() {
    registerFallbackValue(const WorkoutSnapshot());
    registerFallbackValue(const WorkoutPreferences());
  });

  setUp(() {
    repository = _MockWorkoutRepository();
    reminderService = _MockReminderService();
    when(
      () => reminderService.syncPreferences(
        any(),
        dayTotals: any(named: 'dayTotals'),
      ),
    ).thenAnswer((_) async {});
  });

  group('LoadWorkoutDataEvent', () {
    void stubPhone(WorkoutSnapshot snapshot) => when(
      () => repository.loadFromPhone(),
    ).thenAnswer((_) async => right(snapshot));

    blocTest<WorkoutBloc, WorkoutState>(
      'emits loading then loaded state built from the stored snapshot',
      build: () {
        stubPhone(const WorkoutSnapshot());
        when(() => repository.loadSnapshot()).thenAnswer(
          (_) async => right(
            WorkoutSnapshot(
              sessions: [existingSession],
              lastSyncedAt: syncedAt,
            ),
          ),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(const LoadWorkoutDataEvent()),
      expect: () => [
        const WorkoutLoading(),
        isA<WorkoutLoaded>()
            .having((s) => s.dayTotals, 'dayTotals', {todayKey: 10})
            .having((s) => s.sessions, 'sessions', [existingSession])
            .having((s) => s.lastSyncedAt, 'lastSyncedAt', syncedAt),
      ],
      verify: (_) {
        verify(
          () => reminderService.syncPreferences(
            const WorkoutPreferences(),
            dayTotals: {todayKey: 10},
          ),
        ).called(1);
      },
    );

    blocTest<WorkoutBloc, WorkoutState>(
      'emits error when the repository fails to load',
      build: () {
        stubPhone(const WorkoutSnapshot());
        when(
          () => repository.loadSnapshot(),
        ).thenAnswer((_) async => left(storedError));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const LoadWorkoutDataEvent()),
      expect: () => [
        const WorkoutLoading(),
        WorkoutError(storedError),
      ],
    );

    blocTest<WorkoutBloc, WorkoutState>(
      'shows a plan that is on this phone before asking the server',
      build: () {
        final here = WorkoutSnapshot(
          preferences: WorkoutPreferences(
            trainingPlan: const PlanDraft(fullBest: 20).toPlan(today),
          ),
        );
        stubPhone(here);
        when(() => repository.loadSnapshot()).thenAnswer(
          (_) async => right(
            here.copyWith(sessions: [existingSession], lastSyncedAt: syncedAt),
          ),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(const LoadWorkoutDataEvent()),
      expect: () => [
        const WorkoutLoading(),
        isA<WorkoutLoaded>()
            .having((s) => s.sessions, 'sessions', isEmpty)
            .having((s) => s.isSyncing, 'isSyncing', isTrue),
        isA<WorkoutLoaded>()
            .having((s) => s.sessions, 'sessions', [existingSession])
            .having((s) => s.dayTotals, 'dayTotals', {todayKey: 10})
            .having((s) => s.lastSyncedAt, 'lastSyncedAt', syncedAt)
            .having((s) => s.isSyncing, 'isSyncing', isFalse),
      ],
    );
  });

  group('AddManualRepsEvent', () {
    blocTest<WorkoutBloc, WorkoutState>(
      'adds a manual session, bumps today total, and arms undo',
      build: () {
        stubSaveSuccess();
        return buildBloc();
      },
      seed: loadedState,
      act: (bloc) => bloc.add(const AddManualRepsEvent(10)),
      expect: () => [
        isA<WorkoutLoaded>()
            .having(
              (s) => s.dayTotals.values.fold<int>(
                0,
                (sum, reps) => sum + reps,
              ),
              'total reps',
              10,
            )
            .having((s) => s.sessions.length, 'session count', 1)
            .having(
              (s) => s.sessions.single.source,
              'session source',
              WorkoutSource.manual,
            )
            .having((s) => s.pendingUndo?.reps, 'pending undo reps', 10),
        isA<WorkoutLoaded>()
            .having((s) => s.lastSyncedAt, 'lastSyncedAt', syncedAt)
            .having((s) => s.syncError, 'syncError', isNull),
      ],
    );

    blocTest<WorkoutBloc, WorkoutState>(
      'ignores non-positive rep counts',
      build: buildBloc,
      seed: loadedState,
      act: (bloc) => bloc.add(const AddManualRepsEvent(0)),
      expect: () => const <WorkoutState>[],
      verify: (_) {
        verifyNever(() => repository.saveSnapshot(any()));
      },
    );

    blocTest<WorkoutBloc, WorkoutState>(
      'surfaces a sync error when persisting fails',
      build: () {
        when(
          () => repository.saveSnapshot(any()),
        ).thenAnswer((_) async => left(storedError));
        return buildBloc();
      },
      seed: loadedState,
      act: (bloc) => bloc.add(const AddManualRepsEvent(5)),
      expect: () => [
        isA<WorkoutLoaded>().having(
          (s) => s.dayTotals.values.fold<int>(
            0,
            (sum, reps) => sum + reps,
          ),
          'total reps',
          5,
        ),
        isA<WorkoutLoaded>().having(
          (s) => s.syncError,
          'syncError',
          storedError,
        ),
      ],
    );
  });

  group('UndoLastEntryEvent', () {
    blocTest<WorkoutBloc, WorkoutState>(
      'removes the pending session and reverts the day total',
      build: () {
        stubSaveSuccess();
        return buildBloc();
      },
      seed: () => loadedState(
        dayTotals: {todayKey: 10},
        sessions: [existingSession],
        pendingUndo: PendingUndo(
          sessionId: existingSession.id,
          reps: existingSession.reps,
          date: existingSession.date,
        ),
      ),
      act: (bloc) => bloc.add(const UndoLastEntryEvent()),
      expect: () => [
        isA<WorkoutLoaded>()
            .having((s) => s.dayTotals, 'dayTotals', isEmpty)
            .having((s) => s.sessions, 'sessions', isEmpty)
            .having((s) => s.pendingUndo, 'pendingUndo', isNull),
        isA<WorkoutLoaded>().having(
          (s) => s.lastSyncedAt,
          'lastSyncedAt',
          syncedAt,
        ),
      ],
    );

    blocTest<WorkoutBloc, WorkoutState>(
      'does nothing when there is no pending undo',
      build: buildBloc,
      seed: () => loadedState(
        dayTotals: {todayKey: 10},
        sessions: [existingSession],
      ),
      act: (bloc) => bloc.add(const UndoLastEntryEvent()),
      expect: () => const <WorkoutState>[],
      verify: (_) {
        verifyNever(() => repository.saveSnapshot(any()));
      },
    );
  });

  group('SaveLiveSessionEvent', () {
    blocTest<WorkoutBloc, WorkoutState>(
      'adds a live session and clears any pending undo',
      build: () {
        stubSaveSuccess();
        return buildBloc();
      },
      seed: () => loadedState(
        dayTotals: {todayKey: 10},
        sessions: [existingSession],
        pendingUndo: PendingUndo(
          sessionId: existingSession.id,
          reps: existingSession.reps,
          date: existingSession.date,
        ),
      ),
      act: (bloc) => bloc.add(
        const SaveLiveSessionEvent(
          reps: 25,
          duration: Duration(minutes: 3),
          sessionId: 'live-1',
          avgRepDuration: Duration(seconds: 7),
          manualAdjustments: 2,
          effortScore: 8,
          latestHeartRate: 142.5,
          activeCalories: 18.75,
        ),
      ),
      expect: () => [
        isA<WorkoutLoaded>()
            .having(
              (s) => s.dayTotals.values.fold<int>(
                0,
                (sum, reps) => sum + reps,
              ),
              'total reps',
              35,
            )
            .having((s) => s.sessions.length, 'session count', 2)
            .having(
              (s) => s.sessions.map((session) => session.id),
              'session ids',
              contains('live-1'),
            )
            .having(
              (s) => s.sessions
                  .firstWhere(
                    (session) => session.id == 'live-1',
                  )
                  .averageRepDuration,
              'average rep duration',
              const Duration(seconds: 7),
            )
            .having(
              (s) => s.sessions
                  .firstWhere(
                    (session) => session.id == 'live-1',
                  )
                  .manualAdjustments,
              'manual adjustments',
              2,
            )
            .having(
              (s) => s.sessions
                  .firstWhere(
                    (session) => session.id == 'live-1',
                  )
                  .effortScore,
              'effort score',
              8,
            )
            .having(
              (s) => s.sessions
                  .firstWhere(
                    (session) => session.id == 'live-1',
                  )
                  .latestHeartRate,
              'latest heart rate',
              142.5,
            )
            .having(
              (s) => s.sessions
                  .firstWhere(
                    (session) => session.id == 'live-1',
                  )
                  .activeCalories,
              'active calories',
              18.75,
            )
            .having((s) => s.pendingUndo, 'pendingUndo', isNull),
        isA<WorkoutLoaded>().having(
          (s) => s.lastSyncedAt,
          'lastSyncedAt',
          syncedAt,
        ),
      ],
    );
  });

  blocTest<WorkoutBloc, WorkoutState>(
    'a set counts for the day it was done, not the day it was saved',
    setUp: stubSaveSuccess,
    build: buildBloc,
    seed: loadedState,
    act: (bloc) => bloc.add(
      SaveLiveSessionEvent(
        reps: 12,
        duration: const Duration(seconds: 40),
        // Saved a few minutes later, on the other side of midnight.
        endedAt: DateTime(2026, 12, 20, 23, 58),
      ),
    ),
    verify: (bloc) {
      final state = bloc.state as WorkoutLoaded;
      expect(state.dayTotals, {'2026-12-20': 12});
      expect(state.sessions.single.date, DateTime(2026, 12, 20, 23, 58));
    },
  );

  group('DeleteSessionEvent', () {
    blocTest<WorkoutBloc, WorkoutState>(
      'removes the session and its reps from the day total',
      build: () {
        stubSaveSuccess();
        return buildBloc();
      },
      seed: () => loadedState(
        dayTotals: {todayKey: 10},
        sessions: [existingSession],
      ),
      act: (bloc) => bloc.add(DeleteSessionEvent(existingSession.id)),
      expect: () => [
        isA<WorkoutLoaded>()
            .having((s) => s.dayTotals, 'dayTotals', isEmpty)
            .having((s) => s.sessions, 'sessions', isEmpty),
        isA<WorkoutLoaded>().having(
          (s) => s.lastSyncedAt,
          'lastSyncedAt',
          syncedAt,
        ),
      ],
    );

    blocTest<WorkoutBloc, WorkoutState>(
      'ignores unknown session ids',
      build: buildBloc,
      seed: () => loadedState(
        dayTotals: {todayKey: 10},
        sessions: [existingSession],
      ),
      act: (bloc) => bloc.add(const DeleteSessionEvent('missing')),
      expect: () => const <WorkoutState>[],
    );
  });

  group('UpdateSessionRepsEvent', () {
    blocTest<WorkoutBloc, WorkoutState>(
      'applies the rep delta to the session and day total',
      build: () {
        stubSaveSuccess();
        return buildBloc();
      },
      seed: () => loadedState(
        dayTotals: {todayKey: 10},
        sessions: [existingSession],
      ),
      act: (bloc) => bloc.add(
        UpdateSessionRepsEvent(sessionId: existingSession.id, reps: 14),
      ),
      expect: () => [
        isA<WorkoutLoaded>()
            .having((s) => s.dayTotals[todayKey], 'today total', 14)
            .having((s) => s.sessions.single.reps, 'session reps', 14),
        isA<WorkoutLoaded>().having(
          (s) => s.lastSyncedAt,
          'lastSyncedAt',
          syncedAt,
        ),
      ],
    );

    blocTest<WorkoutBloc, WorkoutState>(
      'deletes the session when reps drop to zero',
      build: () {
        stubSaveSuccess();
        return buildBloc();
      },
      seed: () => loadedState(
        dayTotals: {todayKey: 10},
        sessions: [existingSession],
      ),
      act: (bloc) => bloc.add(
        UpdateSessionRepsEvent(sessionId: existingSession.id, reps: 0),
      ),
      expect: () => [
        isA<WorkoutLoaded>()
            .having((s) => s.dayTotals, 'dayTotals', isEmpty)
            .having((s) => s.sessions, 'sessions', isEmpty),
        isA<WorkoutLoaded>().having(
          (s) => s.lastSyncedAt,
          'lastSyncedAt',
          syncedAt,
        ),
      ],
    );

    blocTest<WorkoutBloc, WorkoutState>(
      'does nothing when the rep count is unchanged',
      build: buildBloc,
      seed: () => loadedState(
        dayTotals: {todayKey: 10},
        sessions: [existingSession],
      ),
      act: (bloc) => bloc.add(
        UpdateSessionRepsEvent(
          sessionId: existingSession.id,
          reps: existingSession.reps,
        ),
      ),
      expect: () => const <WorkoutState>[],
    );
  });

  group('UpdatePreferencesEvent', () {
    const updatedPreferences = WorkoutPreferences(
      reminderHour: 6,
      reminderMinute: 45,
    );

    blocTest<WorkoutBloc, WorkoutState>(
      'stores the new preferences and reschedules reminders',
      build: () {
        stubSaveSuccess();
        return buildBloc();
      },
      seed: loadedState,
      act: (bloc) => bloc.add(
        const UpdatePreferencesEvent(updatedPreferences),
      ),
      verify: (bloc) {
        final state = bloc.state as WorkoutLoaded;
        final chosen = state.preferences;
        expect(chosen.reminderHour, 6);
        expect(chosen.reminderMinute, 45);
        // And when that was, so that no other phone undoes it.
        expect(chosen.changedAt.keys, WorkoutPreferences.reminderTime);
        expect(chosen.changedAt['reminderHour']!.isBefore(today), isFalse);
        expect(state.lastSyncedAt, syncedAt);
        final reminderSync = verify(
          () => reminderService.syncPreferences(
            chosen,
            dayTotals: captureAny(named: 'dayTotals'),
          ),
        )..called(1);
        expect(reminderSync.captured.single, isEmpty);
      },
    );

    blocTest<WorkoutBloc, WorkoutState>(
      'choosing what was already chosen is not a change',
      setUp: stubSaveSuccess,
      build: buildBloc,
      seed: loadedState,
      act: (bloc) =>
          bloc.add(const UpdatePreferencesEvent(WorkoutPreferences())),
      verify: (bloc) => expect(
        (bloc.state as WorkoutLoaded).preferences.changedAt,
        isEmpty,
      ),
    );
  });

  group('ResetWorkoutDataEvent', () {
    final cleared = WorkoutSnapshot(historyClearedAt: today);

    blocTest<WorkoutBloc, WorkoutState>(
      'is empty at once, and then lets the server know',
      build: () {
        when(
          () => repository.resetSnapshot(),
        ).thenAnswer((_) async => right(cleared));
        stubSaveSuccess();
        return buildBloc();
      },
      seed: () => loadedState(
        dayTotals: {todayKey: 10},
        sessions: [existingSession],
      ),
      act: (bloc) => bloc.add(const ResetWorkoutDataEvent()),
      expect: () => [
        isA<WorkoutLoaded>()
            .having((s) => s.dayTotals, 'dayTotals', isEmpty)
            .having((s) => s.sessions, 'sessions', isEmpty)
            .having((s) => s.lastSyncedAt, 'lastSyncedAt', isNull),
        isA<WorkoutLoaded>()
            .having((s) => s.sessions, 'sessions', isEmpty)
            .having((s) => s.lastSyncedAt, 'lastSyncedAt', syncedAt),
      ],
      verify: (_) {
        final sent =
            verify(() => repository.saveSnapshot(captureAny())).captured.single
                as WorkoutSnapshot;
        expect(sent.historyClearedAt, today);
      },
    );
  });

  group('BringInSessionsEvent', () {
    WorkoutSession fromWatch(String id, int reps, {DateTime? at}) =>
        WorkoutSession(
          id: id,
          date: at ?? today,
          reps: reps,
          source: WorkoutSource.manual,
        );

    blocTest<WorkoutBloc, WorkoutState>(
      'counts each set once, however often it is handed over',
      setUp: stubSaveSuccess,
      build: buildBloc,
      seed: () => loadedState(
        dayTotals: {todayKey: 10},
        sessions: [existingSession],
      ),
      act: (bloc) => bloc
        ..add(BringInSessionsEvent([fromWatch('watch-a', 5)]))
        ..add(
          BringInSessionsEvent([
            fromWatch('watch-a', 5),
            fromWatch('watch-b', 3),
            fromWatch('watch-b', 3),
          ]),
        ),
      verify: (bloc) {
        final state = bloc.state as WorkoutLoaded;
        expect(state.dayTotals, {todayKey: 18});
        expect(
          state.sessions.map((session) => session.id).toSet(),
          {'session-1', 'watch-a', 'watch-b'},
        );
        expect(state.pendingUndo, isNull);
      },
    );

    blocTest<WorkoutBloc, WorkoutState>(
      'puts late reps on the day they were done',
      setUp: stubSaveSuccess,
      build: buildBloc,
      seed: loadedState,
      act: (bloc) => bloc.add(
        BringInSessionsEvent([
          fromWatch('watch-late', 20, at: DateTime(2026, 12, 1, 23, 58)),
        ]),
      ),
      verify: (bloc) => expect(
        (bloc.state as WorkoutLoaded).dayTotals,
        {'2026-12-01': 20},
      ),
    );

    blocTest<WorkoutBloc, WorkoutState>(
      'lets go of reps from before the history was cleared',
      setUp: stubSaveSuccess,
      build: buildBloc,
      seed: () => loadedState().copyWith(
        historyClearedAt: DateTime(2026, 12, 10),
      ),
      act: (bloc) => bloc.add(
        BringInSessionsEvent([
          fromWatch('watch-old', 20, at: DateTime(2026, 12)),
        ]),
      ),
      verify: (bloc) {
        final state = bloc.state as WorkoutLoaded;
        expect(state.sessions, isEmpty);
        // Named as gone, so the watch hears that it can stop sending it.
        expect(state.deletedSessionIds, ['watch-old']);
      },
    );

    blocTest<WorkoutBloc, WorkoutState>(
      'does not bring back a set that was deleted here',
      build: buildBloc,
      seed: () => loadedState().copyWith(deletedSessionIds: ['watch-a']),
      act: (bloc) => bloc.add(BringInSessionsEvent([fromWatch('watch-a', 5)])),
      expect: () => <WorkoutState>[],
    );
  });

  blocTest<WorkoutBloc, WorkoutState>(
    'saving on the phone and on the watch at once saves one set',
    setUp: stubSaveSuccess,
    build: buildBloc,
    seed: loadedState,
    act: (bloc) {
      const save = SaveLiveSessionEvent(
        sessionId: 'one-set',
        reps: 2,
        duration: Duration(seconds: 6),
        repMarks: [RepMark.counted, RepMark.byHand],
      );
      bloc
        ..add(save)
        ..add(save);
    },
    verify: (bloc) {
      final state = bloc.state as WorkoutLoaded;
      expect(state.sessions, hasLength(1));
      expect(state.dayTotals, {todayKey: 2});
      expect(state.marksOn(today), [RepMark.counted, RepMark.byHand]);
    },
  );

  blocTest<WorkoutBloc, WorkoutState>(
    'a set the health app took is marked without another backup',
    build: buildBloc,
    seed: () => loadedState(
      dayTotals: {todayKey: 10},
      sessions: [existingSession],
    ),
    act: (bloc) => bloc.add(const MarkSessionInHealthEvent('session-1')),
    verify: (bloc) {
      expect((bloc.state as WorkoutLoaded).sessions.single.isInHealth, isTrue);
      verifyNever(() => repository.saveSnapshot(any()));
    },
  );

  test('a set logged while another is being backed up is kept', () async {
    final first = Completer<void>();
    var saves = 0;
    when(() => repository.saveSnapshot(any())).thenAnswer((call) async {
      final sent = call.positionalArguments.first as WorkoutSnapshot;
      if (saves++ == 0) await first.future;
      return right(sent.copyWith(lastSyncedAt: syncedAt));
    });
    final bloc = buildBloc()..emit(loadedState());
    addTearDown(bloc.close);

    bloc.add(const AddManualRepsEvent(10));
    await pumpEventQueue();
    bloc.add(const AddManualRepsEvent(4));
    await pumpEventQueue();
    first.complete();
    await pumpEventQueue();

    final state = bloc.state as WorkoutLoaded;
    expect(state.dayTotals, {todayKey: 14});
    expect(state.sessions, hasLength(2));
    expect(state.pendingUndo?.reps, 4);
    expect(state.lastSyncedAt, syncedAt);
  });

  test('the first backup brings in sets from another phone', () async {
    final elsewhere = WorkoutSession(
      id: 'other-phone',
      date: today.subtract(const Duration(minutes: 5)),
      reps: 7,
      source: WorkoutSource.live,
    );
    when(() => repository.saveSnapshot(any())).thenAnswer((call) async {
      final sent = call.positionalArguments.first as WorkoutSnapshot;
      return right(sent.mergeWith(WorkoutSnapshot(sessions: [elsewhere])));
    });
    final bloc = buildBloc()..emit(loadedState());
    addTearDown(bloc.close);

    bloc.add(const AddManualRepsEvent(10));
    await pumpEventQueue();

    final state = bloc.state as WorkoutLoaded;
    expect(state.sessions, contains(elsewhere));
    expect(state.totalAllTime, 17);
  });
}
