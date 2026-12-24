import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:pushlog/core/utils/moments.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';

class WorkoutSnapshot extends Equatable {
  const WorkoutSnapshot({
    this.dayTotals = const {},
    this.sessions = const [],
    this.preferences = const WorkoutPreferences(),
    this.updatedAt,
    this.lastSyncedAt,
    this.deletedSessionIds = const [],
    this.historyClearedAt,
  });

  factory WorkoutSnapshot.fromJson(Map<String, dynamic> json) {
    final snapshot = WorkoutSnapshot(
      dayTotals: (json['dayTotals'] as Map<String, dynamic>? ?? const {}).map(
        (key, value) => MapEntry(
          key,
          (value as num).toInt(),
        ),
      ),
      sessions: (json['sessions'] as List<dynamic>? ?? const [])
          .map(
            (session) => WorkoutSession.fromJson(
              Map<String, dynamic>.from(session as Map),
            ),
          )
          .toList(),
      preferences: WorkoutPreferences.fromJson(
        Map<String, dynamic>.from(
          json['preferences'] as Map? ?? const {},
        ),
      ),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
      lastSyncedAt: json['lastSyncedAt'] != null
          ? DateTime.tryParse(
              json['lastSyncedAt'] as String,
            )
          : null,
      deletedSessionIds: [
        ...(json['deletedSessionIds'] as List<dynamic>? ?? const [])
            .whereType<String>(),
      ],
      historyClearedAt: DateTime.tryParse(
        json['historyClearedAt'] as String? ?? '',
      ),
    );
    return snapshot.sessions.isEmpty ? snapshot : snapshot.normalized();
  }

  final Map<String, int> dayTotals;
  final List<WorkoutSession> sessions;
  final WorkoutPreferences preferences;

  /// How recent everything in here is that has no time of its own.
  ///
  /// Whatever was changed since 1.3.0 has one, so this is about what older
  /// apps did. On the server it is when someone last saved anything. On a
  /// phone it is when an older app last did, and nothing once that has gone
  /// up: from then on only another phone can have more to say about it.
  final DateTime? updatedAt;
  final DateTime? lastSyncedAt;

  /// Sessions someone removed, newest first.
  ///
  /// Merging two devices adds their sessions together, so without this a
  /// deleted session would come back from whichever device still had it.
  final List<String> deletedSessionIds;

  /// When the history was cleared. Anything recorded up to then is gone from
  /// every device, whichever syncs first.
  final DateTime? historyClearedAt;

  /// Far more deletions than anyone makes, and few enough to sync quickly.
  static const int maximumDeletedIds = 1000;

  /// Nothing to lose by taking another copy whole. A cleared or trimmed
  /// history is not empty in this sense: it has something to say.
  bool get isEmpty =>
      dayTotals.isEmpty &&
      sessions.isEmpty &&
      deletedSessionIds.isEmpty &&
      historyClearedAt == null &&
      preferences == const WorkoutPreferences();

  /// Whether an older app changed something here and never got to send it.
  /// The other side cannot have it, however recently that was saved.
  bool get _hasUnsent {
    final saved = updatedAt;
    final synced = lastSyncedAt;
    return saved != null && (synced == null || saved.isAfter(synced));
  }

  WorkoutSnapshot normalized() {
    if (sessions.isEmpty) {
      return copyWith(dayTotals: Map<String, int>.from(dayTotals));
    }

    final normalizedSessions = List<WorkoutSession>.from(sessions)
      ..sort((left, right) => right.date.compareTo(left.date));

    return copyWith(
      dayTotals: _totalsFromSessions(normalizedSessions),
      sessions: normalizedSessions,
    );
  }

  /// Brings two devices together.
  ///
  /// Every session from either side is kept, once, in its latest corrected
  /// form, except those that were deleted or cleared on one of them. Merging
  /// the same copies again changes nothing, so it is always safe to repeat.
  WorkoutSnapshot mergeWith(WorkoutSnapshot other) {
    // A phone nothing has been done on yet has no say in anything.
    if (isEmpty) return other;
    if (other.isEmpty) return this;

    final deleted = {
      ...deletedSessionIds,
      ...other.deletedSessionIds,
    }.take(maximumDeletedIds).toList();
    final clearedAt = _latest(historyClearedAt, other.historyClearedAt);
    final gone = deleted.toSet();
    final isLaterSave =
        _hasUnsent || (isLater(updatedAt, other.updatedAt) ?? false);

    final sessionsById = <String, WorkoutSession>{};
    for (final session in sessions.followedBy(other.sessions)) {
      if (gone.contains(session.id)) continue;
      if (clearedAt != null && !session.date.isAfter(clearedAt)) continue;
      sessionsById.update(
        session.id,
        (existing) => existing.newerOf(session, isLaterSave: isLaterSave),
        ifAbsent: () => session,
      );
    }
    final mergedSessions = sessionsById.values.toList()
      ..sort((left, right) => right.date.compareTo(left.date));
    // The first versions kept a total per day and no sessions. With nothing
    // to rebuild those totals from, keep them as they are.
    final hasOnlyTotals = sessions.isEmpty && other.sessions.isEmpty;

    return WorkoutSnapshot(
      dayTotals: hasOnlyTotals && clearedAt == null
          ? {...other.dayTotals, ...dayTotals}
          : _totalsFromSessions(mergedSessions),
      sessions: mergedSessions,
      preferences: preferences.mergeWith(
        other.preferences,
        isLaterSave: isLaterSave,
      ),
      updatedAt: _latest(updatedAt, other.updatedAt),
      lastSyncedAt: _latest(lastSyncedAt, other.lastSyncedAt),
      deletedSessionIds: deleted,
      historyClearedAt: clearedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'dayTotals': dayTotals,
    'sessions': sessions.map((session) => session.toJson()).toList(),
    'preferences': preferences.toJson(),
    'updatedAt': updatedAt?.toIso8601String(),
    'lastSyncedAt': lastSyncedAt?.toIso8601String(),
    if (deletedSessionIds.isNotEmpty) 'deletedSessionIds': deletedSessionIds,
    if (historyClearedAt != null)
      'historyClearedAt': historyClearedAt!.toIso8601String(),
  };

  String toPrettyJson() => const JsonEncoder.withIndent(
    '  ',
  ).convert(toJson());

  WorkoutSnapshot copyWith({
    Map<String, int>? dayTotals,
    List<WorkoutSession>? sessions,
    WorkoutPreferences? preferences,
    DateTime? Function()? updatedAt,
    DateTime? lastSyncedAt,
    List<String>? deletedSessionIds,
    DateTime? historyClearedAt,
  }) {
    return WorkoutSnapshot(
      dayTotals: dayTotals ?? this.dayTotals,
      sessions: sessions ?? this.sessions,
      preferences: preferences ?? this.preferences,
      updatedAt: updatedAt != null ? updatedAt() : this.updatedAt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      deletedSessionIds: deletedSessionIds ?? this.deletedSessionIds,
      historyClearedAt: historyClearedAt ?? this.historyClearedAt,
    );
  }

  @override
  List<Object?> get props => [
    dayTotals,
    sessions,
    preferences,
    updatedAt,
    lastSyncedAt,
    deletedSessionIds,
    historyClearedAt,
  ];

  static Map<String, int> _totalsFromSessions(
    List<WorkoutSession> sessions,
  ) {
    final totals = <String, int>{};
    for (final session in sessions) {
      final key = _dayKey(session.date);
      totals[key] = (totals[key] ?? 0) + session.reps;
    }
    return totals;
  }

  static String _dayKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static DateTime? _latest(DateTime? left, DateTime? right) {
    if (left == null) return right;
    if (right == null) return left;
    return left.isAfter(right) ? left : right;
  }
}
