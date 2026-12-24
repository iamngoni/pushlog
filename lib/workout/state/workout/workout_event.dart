//
//  pushlog
//  workout_event.dart
//
//  Created by Ngonidzashe Mangudya on 2026/04/16.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//

part of 'workout_bloc.dart';

@freezed
sealed class WorkoutEvent with _$WorkoutEvent {
  const factory WorkoutEvent.load() = LoadWorkoutDataEvent;

  const factory WorkoutEvent.addManualReps(int reps) = AddManualRepsEvent;

  const factory WorkoutEvent.undoLastEntry() = UndoLastEntryEvent;

  const factory WorkoutEvent.saveLiveSession({
    required int reps,
    required Duration duration,
    String? sessionId,
    Duration? avgRepDuration,
    @Default(0) int manualAdjustments,
    int? effortScore,
    double? latestHeartRate,
    double? activeCalories,

    /// When the set was done, which can be a while before it is saved.
    DateTime? endedAt,

    /// How deep each rep went, in the order they were done.
    @Default([]) List<RepMark> repMarks,
  }) = SaveLiveSessionEvent;

  /// Sets logged away from this phone, such as with a button on the watch.
  const factory WorkoutEvent.bringInSessions(List<WorkoutSession> sessions) =
      BringInSessionsEvent;

  const factory WorkoutEvent.deleteSession(String sessionId) =
      DeleteSessionEvent;

  const factory WorkoutEvent.updateSessionReps({
    required String sessionId,
    required int reps,
  }) = UpdateSessionRepsEvent;

  /// The phone's health app has taken a set as a workout.
  const factory WorkoutEvent.markSessionInHealth(String sessionId) =
      MarkSessionInHealthEvent;

  const factory WorkoutEvent.updatePreferences(WorkoutPreferences preferences) =
      UpdatePreferencesEvent;

  const factory WorkoutEvent.sync() = SyncWorkoutDataEvent;

  const factory WorkoutEvent.reset() = ResetWorkoutDataEvent;
}
