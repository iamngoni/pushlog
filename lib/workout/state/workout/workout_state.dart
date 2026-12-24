//
//  pushlog
//  workout_state.dart
//
//  Created by Ngonidzashe Mangudya on 2026/04/16.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//

part of 'workout_bloc.dart';

sealed class WorkoutState extends Equatable {
  const WorkoutState();
}

class WorkoutInitial extends WorkoutState {
  const WorkoutInitial();

  @override
  List<Object?> get props => [];
}

class WorkoutLoading extends WorkoutState {
  const WorkoutLoading();

  @override
  List<Object?> get props => [];
}

class PendingUndo extends Equatable {
  const PendingUndo({
    required this.sessionId,
    required this.reps,
    required this.date,
  });

  final String sessionId;
  final int reps;
  final DateTime date;

  @override
  List<Object?> get props => [sessionId, reps, date];
}

class WorkoutLoaded extends WorkoutState {
  const WorkoutLoaded({
    required this.dayTotals,
    required this.sessions,
    required this.preferences,
    this.lastSyncedAt,
    this.isSyncing = false,
    this.syncError,
    this.pendingUndo,
    this.deletedSessionIds = const [],
    this.historyClearedAt,
    this.updatedAt,
  });

  final Map<String, int> dayTotals;
  final List<WorkoutSession> sessions;
  final WorkoutPreferences preferences;
  final DateTime? lastSyncedAt;
  final bool isSyncing;

  /// Why the last backup did not go through, or null if it did.
  final ApplicationError? syncError;
  final PendingUndo? pendingUndo;

  /// Carried so every save can pass them on. See [WorkoutSnapshot].
  final List<String> deletedSessionIds;
  final DateTime? historyClearedAt;
  final DateTime? updatedAt;

  int get todayCount => countOn(DateTime.now());

  int countOn(DateTime date) => dayTotals[dayKeyOf(date)] ?? 0;

  DayLog logOn(DateTime date) => DayLog.of(date, sessions);

  /// One mark for every rep of the day.
  ///
  /// Days from before each set was kept only have a total. Those reps are
  /// drawn as counted, with no depth.
  List<RepMark> marksOn(DateTime date) {
    final marks = logOn(date).marks;
    return [
      ...marks,
      for (var rep = marks.length; rep < countOn(date); rep++) RepMark.counted,
    ];
  }

  /// The newest reps there are, up to [atMost], oldest of them first.
  List<RepMark> latestReps({required int atMost}) {
    final logs = DayLog.group(sessions);
    final newestFirst = <RepMark>[];
    for (final key in dayTotals.keys.toList()..sort((a, b) => b.compareTo(a))) {
      if (newestFirst.length >= atMost) break;
      final marks = logs[key]?.marks ?? const <RepMark>[];
      final unknown = (dayTotals[key] ?? 0) - marks.length;
      newestFirst.addAll([
        for (var rep = 0; rep < unknown; rep++) RepMark.counted,
        ...marks.reversed,
      ]);
    }
    return newestFirst.take(atMost).toList().reversed.toList();
  }

  int get streak {
    var cursor = dateOnly(DateTime.now());
    if (countOn(cursor) == 0) cursor = addDays(cursor, -1);
    var count = 0;
    while (countOn(cursor) > 0) {
      count++;
      cursor = addDays(cursor, -1);
    }
    return count;
  }

  PlannedSession? get todayPlan {
    return preferences.trainingPlan?.sessionFor(DateTime.now());
  }

  /// Sessions the plan asks for between Monday and Sunday this week.
  int get plannedSessionsThisWeek {
    final plan = preferences.trainingPlan;
    if (plan == null) return 0;
    final monday = mondayOf(DateTime.now());
    return [
      for (var day = 0; day < DateTime.daysPerWeek; day++) addDays(monday, day),
    ].where(plan.isTrainingDay).length;
  }

  /// Days trained this week, up to the number planned.
  ///
  /// Any day counts. Someone who trains on Tuesday instead of Monday has
  /// done the session, and the plan says as much.
  int get sessionsDoneThisWeek {
    final planned = plannedSessionsThisWeek;
    final now = DateTime.now();
    final monday = mondayOf(now);
    var done = 0;
    for (var day = 0; day < now.weekday; day++) {
      if (isSessionDone(addDays(monday, day))) done++;
    }
    return done > planned ? planned : done;
  }

  /// A past day with any reps is a session done. Today only becomes one when
  /// its reps are finished, so it does not claim to be done after one.
  bool isSessionDone(DateTime date) {
    final reps = countOn(date);
    if (reps == 0) return false;
    if (!isSameDay(date, DateTime.now())) return true;
    final session = preferences.trainingPlan?.sessionFor(date);
    return session == null ||
        !session.isTrainingDay ||
        reps >= session.totalReps;
  }

  int get weekCount {
    final now = DateTime.now();
    final monday = mondayOf(now);
    var total = 0;
    for (var day = 0; day < now.weekday; day++) {
      total += countOn(addDays(monday, day));
    }
    return total;
  }

  int get bestDay {
    if (dayTotals.values.isEmpty) return 0;
    return dayTotals.values.reduce(
      (a, b) => a > b ? a : b,
    );
  }

  int get totalAllTime => dayTotals.values.fold(0, (sum, v) => sum + v);

  WorkoutLoaded copyWith({
    Map<String, int>? dayTotals,
    List<WorkoutSession>? sessions,
    WorkoutPreferences? preferences,
    DateTime? lastSyncedAt,
    bool? isSyncing,
    ApplicationError? Function()? syncError,
    PendingUndo? Function()? pendingUndo,
    List<String>? deletedSessionIds,
    DateTime? historyClearedAt,
    DateTime? Function()? updatedAt,
  }) => WorkoutLoaded(
    dayTotals: dayTotals ?? this.dayTotals,
    sessions: sessions ?? this.sessions,
    preferences: preferences ?? this.preferences,
    lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    isSyncing: isSyncing ?? this.isSyncing,
    syncError: syncError != null ? syncError() : this.syncError,
    pendingUndo: pendingUndo != null ? pendingUndo() : this.pendingUndo,
    deletedSessionIds: deletedSessionIds ?? this.deletedSessionIds,
    historyClearedAt: historyClearedAt ?? this.historyClearedAt,
    updatedAt: updatedAt != null ? updatedAt() : this.updatedAt,
  );

  @override
  List<Object?> get props => [
    dayTotals,
    sessions,
    preferences,
    lastSyncedAt,
    isSyncing,
    syncError,
    pendingUndo,
    deletedSessionIds,
    historyClearedAt,
    updatedAt,
  ];
}

class WorkoutError extends WorkoutState {
  const WorkoutError(this.error);

  final ApplicationError error;

  @override
  List<Object?> get props => [error];
}
