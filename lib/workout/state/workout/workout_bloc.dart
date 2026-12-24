//
//  pushlog
//  workout_bloc.dart
//
//  Created by Ngonidzashe Mangudya on 2026/04/16.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//

import 'dart:developer' as dev;

import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart' show Either;
import 'package:equatable/equatable.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:pushlog/core/models/data/application_error.dart';
import 'package:pushlog/core/services/reminder_service.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/core/utils/ids.dart';
import 'package:pushlog/training/models/training_plan.dart';
import 'package:pushlog/workout/models/data/day_log.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';
import 'package:pushlog/workout/models/data/workout_snapshot.dart';
import 'package:pushlog/workout/models/repos/abs/workout_repository.dart';

part 'workout_bloc.freezed.dart';
part 'workout_event.dart';
part 'workout_state.dart';

@injectable
class WorkoutBloc extends Bloc<WorkoutEvent, WorkoutState> {
  WorkoutBloc({
    required WorkoutRepository repository,
    required ReminderService reminderService,
  }) : _repository = repository,
       _reminderService = reminderService,
       super(const WorkoutInitial()) {
    on<LoadWorkoutDataEvent>(_onLoadWorkoutData);
    on<AddManualRepsEvent>(_onAddManualReps);
    on<UndoLastEntryEvent>(_onUndoLastEntry);
    on<SaveLiveSessionEvent>(_onSaveLiveSession);
    on<BringInSessionsEvent>(_onBringInSessions);
    on<DeleteSessionEvent>(_onDeleteSession);
    on<UpdateSessionRepsEvent>(_onUpdateSessionReps);
    on<MarkSessionInHealthEvent>(_onMarkSessionInHealth);
    on<UpdatePreferencesEvent>(_onUpdatePreferences);
    on<SyncWorkoutDataEvent>(_onSyncWorkoutData);
    on<ResetWorkoutDataEvent>(_onResetWorkoutData);
  }

  Future<void> _onLoadWorkoutData(
    LoadWorkoutDataEvent event,
    Emitter<WorkoutState> emit,
  ) async {
    emit(const WorkoutLoading());
    try {
      final phone = await _repository.loadFromPhone();
      final here = phone.fold<WorkoutLoaded?>((_) => null, _stateFromSnapshot);
      // Someone with a plan on this phone can start at once, however slow
      // the signal is. Anyone else may have made theirs on another phone, so
      // that has to be looked up before they are asked for one.
      if (here != null && here.preferences.hasCompletedOnboarding) {
        emit(here.copyWith(isSyncing: true));
        final loading = _repository.loadSnapshot();
        await _syncReminders(here.preferences, here.dayTotals);
        await _takeIn(await loading, emit);
        return;
      }

      final result = await _repository.loadSnapshot();
      final loadedState = result.fold<WorkoutLoaded?>(
        (error) {
          emit(WorkoutError(error));
          return null;
        },
        _stateFromSnapshot,
      );
      if (loadedState == null) return;

      emit(loadedState);
      await _syncReminders(
        loadedState.preferences,
        loadedState.dayTotals,
      );
    } on Exception catch (e, s) {
      dev.log(
        'LoadWorkoutData error',
        error: e,
        stackTrace: s,
      );
      emit(WorkoutError(ApplicationError.unknownError()));
    }
  }

  Future<void> _onAddManualReps(
    AddManualRepsEvent event,
    Emitter<WorkoutState> emit,
  ) async {
    if (state is! WorkoutLoaded) return;
    if (event.reps <= 0) return;

    final current = state as WorkoutLoaded;
    final now = DateTime.now();
    final key = dayKeyOf(now);
    final sessionId = newId();

    final session = WorkoutSession(
      id: sessionId,
      date: now,
      reps: event.reps,
      source: WorkoutSource.manual,
    );

    final updatedTotals = Map<String, int>.from(current.dayTotals);
    updatedTotals[key] = (updatedTotals[key] ?? 0) + event.reps;

    final updatedSessions = [
      session,
      ...current.sessions,
    ]..sort((a, b) => b.date.compareTo(a.date));

    final updatedState = current.copyWith(
      dayTotals: updatedTotals,
      sessions: updatedSessions,
      pendingUndo: () => PendingUndo(
        sessionId: sessionId,
        reps: event.reps,
        date: now,
      ),
    );

    emit(updatedState);
    await _persist(emit);
  }

  Future<void> _onUndoLastEntry(
    UndoLastEntryEvent event,
    Emitter<WorkoutState> emit,
  ) async {
    if (state is! WorkoutLoaded) return;

    final current = state as WorkoutLoaded;
    final undo = current.pendingUndo;
    if (undo == null) return;

    final sessionIndex = current.sessions.indexWhere(
      (s) => s.id == undo.sessionId && s.source == WorkoutSource.manual,
    );

    final updatedSessions = List<WorkoutSession>.from(current.sessions);
    if (sessionIndex >= 0) {
      updatedSessions.removeAt(sessionIndex);
    }

    final key = dayKeyOf(undo.date);
    final updatedTotals = Map<String, int>.from(current.dayTotals);
    final updated = (updatedTotals[key] ?? 0) - undo.reps;
    if (updated <= 0) {
      updatedTotals.remove(key);
    } else {
      updatedTotals[key] = updated;
    }

    final updatedState = current.copyWith(
      dayTotals: updatedTotals,
      sessions: updatedSessions,
      pendingUndo: () => null,
      deletedSessionIds: _withDeleted(current, undo.sessionId),
    );

    emit(updatedState);
    await _persist(emit);
  }

  Future<void> _onSaveLiveSession(
    SaveLiveSessionEvent event,
    Emitter<WorkoutState> emit,
  ) async {
    if (state is! WorkoutLoaded) return;
    if (event.reps <= 0) return;

    final current = state as WorkoutLoaded;
    // Save can be pressed on the phone and on the watch at the same moment.
    if (current.sessions.any((session) => session.id == event.sessionId)) {
      return;
    }
    // A set that ends just before midnight belongs to the day it was done.
    final at = event.endedAt ?? DateTime.now();
    final key = dayKeyOf(at);

    final session = WorkoutSession(
      id: event.sessionId ?? newId(),
      date: at,
      reps: event.reps,
      source: WorkoutSource.live,
      duration: event.duration,
      averageRepDuration: event.avgRepDuration,
      manualAdjustments: event.manualAdjustments,
      effortScore: event.effortScore,
      latestHeartRate: event.latestHeartRate,
      activeCalories: event.activeCalories,
      repMarks: event.repMarks,
    );

    final updatedTotals = Map<String, int>.from(current.dayTotals);
    updatedTotals[key] = (updatedTotals[key] ?? 0) + event.reps;

    final updatedSessions = [
      session,
      ...current.sessions,
    ]..sort((a, b) => b.date.compareTo(a.date));

    final updatedState = current.copyWith(
      dayTotals: updatedTotals,
      sessions: updatedSessions,
      pendingUndo: () => null,
    );

    emit(updatedState);
    await _persist(emit);
  }

  /// Each set arrives with an id of its own, so one that is handed over
  /// twice is only counted once.
  Future<void> _onBringInSessions(
    BringInSessionsEvent event,
    Emitter<WorkoutState> emit,
  ) async {
    final current = state;
    if (current is! WorkoutLoaded) return;

    final known = {
      for (final session in current.sessions) session.id,
      ...current.deletedSessionIds,
    };
    final clearedAt = current.historyClearedAt;
    final arrived = <String, WorkoutSession>{};
    // From before the history was cleared, so it goes the same way.
    final cleared = <String>{};
    for (final session in event.sessions) {
      if (session.reps <= 0 || known.contains(session.id)) continue;
      if (clearedAt != null && !session.date.isAfter(clearedAt)) {
        cleared.add(session.id);
      } else {
        arrived[session.id] = session;
      }
    }
    if (arrived.isEmpty && cleared.isEmpty) return;

    final totals = Map<String, int>.from(current.dayTotals);
    for (final session in arrived.values) {
      totals.update(
        dayKeyOf(session.date),
        (reps) => reps + session.reps,
        ifAbsent: () => session.reps,
      );
    }
    emit(
      current.copyWith(
        dayTotals: totals,
        sessions: [...arrived.values, ...current.sessions]
          ..sort((a, b) => b.date.compareTo(a.date)),
        deletedSessionIds: {
          ...cleared,
          ...current.deletedSessionIds,
        }.take(WorkoutSnapshot.maximumDeletedIds).toList(),
      ),
    );
    await _persist(emit);
  }

  Future<void> _onDeleteSession(
    DeleteSessionEvent event,
    Emitter<WorkoutState> emit,
  ) async {
    if (state is! WorkoutLoaded) return;

    final current = state as WorkoutLoaded;
    final sessionIndex = current.sessions.indexWhere(
      (s) => s.id == event.sessionId,
    );
    if (sessionIndex < 0) return;

    final session = current.sessions[sessionIndex];
    final key = dayKeyOf(session.date);

    final updatedSessions = List<WorkoutSession>.from(current.sessions)
      ..removeAt(sessionIndex);

    final updatedTotals = Map<String, int>.from(current.dayTotals);
    final updated = (updatedTotals[key] ?? 0) - session.reps;
    if (updated <= 0) {
      updatedTotals.remove(key);
    } else {
      updatedTotals[key] = updated;
    }

    var pendingUndo = current.pendingUndo;
    if (pendingUndo?.sessionId == event.sessionId) {
      pendingUndo = null;
    }

    final updatedState = current.copyWith(
      dayTotals: updatedTotals,
      sessions: updatedSessions,
      pendingUndo: () => pendingUndo,
      deletedSessionIds: _withDeleted(current, event.sessionId),
    );

    emit(updatedState);
    await _persist(emit);
  }

  Future<void> _onUpdateSessionReps(
    UpdateSessionRepsEvent event,
    Emitter<WorkoutState> emit,
  ) async {
    if (state is! WorkoutLoaded) return;
    if (event.reps <= 0) {
      add(DeleteSessionEvent(event.sessionId));
      return;
    }

    final current = state as WorkoutLoaded;
    final sessionIndex = current.sessions.indexWhere(
      (s) => s.id == event.sessionId,
    );
    if (sessionIndex < 0) return;

    final existing = current.sessions[sessionIndex];
    if (existing.reps == event.reps) return;

    final key = dayKeyOf(existing.date);
    final delta = event.reps - existing.reps;

    final updatedSessions = List<WorkoutSession>.from(current.sessions);
    updatedSessions[sessionIndex] = existing.corrected(
      reps: event.reps,
      at: DateTime.now(),
    );

    final updatedTotals = Map<String, int>.from(current.dayTotals);
    final updated = (updatedTotals[key] ?? 0) + delta;
    if (updated <= 0) {
      updatedTotals.remove(key);
    } else {
      updatedTotals[key] = updated;
    }

    var pendingUndo = current.pendingUndo;
    if (pendingUndo?.sessionId == event.sessionId) {
      pendingUndo = null;
    }

    final updatedState = current.copyWith(
      dayTotals: updatedTotals,
      sessions: updatedSessions,
      pendingUndo: () => pendingUndo,
    );

    emit(updatedState);
    await _persist(emit);
  }

  /// Kept on screen now and stored by whatever is saved next. It is not
  /// worth sending someone's whole history again on its own account.
  void _onMarkSessionInHealth(
    MarkSessionInHealthEvent event,
    Emitter<WorkoutState> emit,
  ) {
    final current = state;
    if (current is! WorkoutLoaded) return;
    emit(
      current.copyWith(
        sessions: [
          for (final session in current.sessions)
            session.id == event.sessionId
                ? session.copyWith(isInHealth: true)
                : session,
        ],
      ),
    );
  }

  Future<void> _onUpdatePreferences(
    UpdatePreferencesEvent event,
    Emitter<WorkoutState> emit,
  ) async {
    if (state is! WorkoutLoaded) return;

    final current = state as WorkoutLoaded;
    final updatedState = current.copyWith(
      preferences: event.preferences.chosenOver(
        current.preferences,
        at: DateTime.now(),
      ),
      syncError: () => null,
    );
    emit(updatedState);
    await _persist(emit);
  }

  Future<void> _onSyncWorkoutData(
    SyncWorkoutDataEvent event,
    Emitter<WorkoutState> emit,
  ) async {
    if (state is! WorkoutLoaded) return;

    final current = state as WorkoutLoaded;
    final syncingState = current.copyWith(
      isSyncing: true,
      syncError: () => null,
    );
    emit(syncingState);
    await _persist(emit);
  }

  /// Clears what is here first. The server and every other phone hear about
  /// it when there is signal.
  Future<void> _onResetWorkoutData(
    ResetWorkoutDataEvent event,
    Emitter<WorkoutState> emit,
  ) async {
    final result = await _repository.resetSnapshot();
    await result.fold(
      (error) async => emit(WorkoutError(error)),
      (cleared) async {
        emit(_stateFromSnapshot(cleared));
        await _persist(emit);
      },
    );
  }

  WorkoutLoaded _stateFromSnapshot(
    WorkoutSnapshot snapshot,
  ) {
    final normalized = snapshot.normalized();
    final sessions = List<WorkoutSession>.from(
      normalized.sessions,
    )..sort((a, b) => b.date.compareTo(a.date));

    return WorkoutLoaded(
      dayTotals: Map<String, int>.from(normalized.dayTotals),
      sessions: sessions,
      preferences: normalized.preferences,
      lastSyncedAt: normalized.lastSyncedAt,
      deletedSessionIds: normalized.deletedSessionIds,
      historyClearedAt: normalized.historyClearedAt,
      updatedAt: normalized.updatedAt,
    );
  }

  WorkoutSnapshot _snapshotFromState(
    WorkoutLoaded state,
  ) {
    return WorkoutSnapshot(
      dayTotals: Map<String, int>.from(state.dayTotals),
      sessions: List<WorkoutSession>.from(state.sessions),
      preferences: state.preferences,
      updatedAt: state.updatedAt,
      lastSyncedAt: state.lastSyncedAt,
      deletedSessionIds: state.deletedSessionIds,
      historyClearedAt: state.historyClearedAt,
    ).normalized();
  }

  List<String> _withDeleted(WorkoutLoaded state, String sessionId) => {
    sessionId,
    ...state.deletedSessionIds,
  }.take(WorkoutSnapshot.maximumDeletedIds).toList();

  /// Saves what is on screen now, and takes in what comes back.
  Future<void> _persist(Emitter<WorkoutState> emit) async {
    final current = state;
    if (current is! WorkoutLoaded) return;

    final saving = _repository.saveSnapshot(_snapshotFromState(current));
    await _syncReminders(current.preferences, current.dayTotals);
    await _takeIn(await saving, emit);
  }

  /// Folds the result of a backup into whatever is on screen by then.
  ///
  /// A backup can take a while on a poor connection, and another set may
  /// have been logged meanwhile. Going back to how things were before it
  /// would take that set away again.
  Future<void> _takeIn(
    Either<ApplicationError, WorkoutSnapshot> backup,
    Emitter<WorkoutState> emit,
  ) async {
    final latest = state;
    if (latest is! WorkoutLoaded) return;
    await backup.fold(
      (error) async => emit(
        latest.copyWith(isSyncing: false, syncError: () => error),
      ),
      (saved) async {
        final together = _broughtTogether(latest, saved);
        emit(
          together.copyWith(
            lastSyncedAt: saved.lastSyncedAt,
            isSyncing: false,
            syncError: () => null,
          ),
        );
        // Trained on another phone, or changed the plan there.
        if (together.preferences != latest.preferences ||
            !const DeepCollectionEquality().equals(
              together.dayTotals,
              latest.dayTotals,
            )) {
          await _syncReminders(together.preferences, together.dayTotals);
        }
      },
    );
  }

  /// A backup can come back with more than was sent: whatever another phone
  /// has added, changed, deleted or cleared since. When it does not, this
  /// changes nothing.
  ///
  /// What is here is only kept over what is in [saved] when it was changed
  /// after that was sent. The two have been compared already.
  WorkoutLoaded _broughtTogether(WorkoutLoaded state, WorkoutSnapshot saved) {
    final here = _snapshotFromState(state).copyWith(updatedAt: () => null);
    final merged = here.mergeWith(saved);
    return state.copyWith(
      dayTotals: merged.dayTotals,
      sessions: merged.sessions,
      preferences: merged.preferences,
      deletedSessionIds: merged.deletedSessionIds,
      historyClearedAt: merged.historyClearedAt,
      updatedAt: saved.updatedAt == null ? () => null : null,
    );
  }

  Future<void> _syncReminders(
    WorkoutPreferences preferences,
    Map<String, int> dayTotals,
  ) async {
    try {
      await _reminderService.syncPreferences(
        preferences,
        dayTotals: dayTotals,
      );
    } on Exception catch (error, stackTrace) {
      dev.log(
        'Reminder sync error',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  final WorkoutRepository _repository;
  final ReminderService _reminderService;
}
