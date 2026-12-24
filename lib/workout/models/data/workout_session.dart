//
//  pushlog
//  workout_session.dart
//
//  Created by Ngonidzashe Mangudya on 2026/04/16.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//

import 'package:equatable/equatable.dart';
import 'package:pushlog/core/utils/moments.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

enum WorkoutSource {
  manual,
  live,
}

class WorkoutSession extends Equatable {
  const WorkoutSession({
    required this.id,
    required this.date,
    required this.reps,
    required this.source,
    this.duration,
    this.averageRepDuration,
    this.manualAdjustments = 0,
    this.effortScore,
    this.latestHeartRate,
    this.activeCalories,
    this.repMarks = const [],
    this.editedAt,
    this.isInHealth = false,
  });

  factory WorkoutSession.fromJson(
    Map<String, dynamic> json,
  ) {
    return WorkoutSession(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      reps: json['reps'] as int,
      source: WorkoutSource.values.firstWhere(
        (e) => e.name == json['source'],
        orElse: () => WorkoutSource.manual,
      ),
      duration: json['duration'] != null
          ? Duration(
              microseconds: (json['duration'] as num).toInt(),
            )
          : null,
      averageRepDuration: json['averageRepDuration'] != null
          ? Duration(
              microseconds: (json['averageRepDuration'] as num).toInt(),
            )
          : null,
      manualAdjustments: (json['manualAdjustments'] as int?) ?? 0,
      effortScore: (json['effortScore'] as num?)?.toInt(),
      latestHeartRate: (json['latestHeartRate'] as num?)?.toDouble(),
      activeCalories: (json['activeCalories'] as num?)?.toDouble(),
      repMarks: [
        for (final pair in json['repMarks'] as List<dynamic>? ?? const [])
          RepMark.fromPair(pair),
      ],
      editedAt: DateTime.tryParse(json['editedAt'] as String? ?? ''),
      isInHealth: json['inHealth'] == true,
    );
  }

  final String id;
  final DateTime date;
  final int reps;
  final WorkoutSource source;
  final Duration? duration;
  final Duration? averageRepDuration;
  final int manualAdjustments;
  final int? effortScore;
  final double? latestHeartRate;
  final double? activeCalories;

  /// What the camera saw, one entry per rep. Empty for reps added by hand
  /// and for sessions saved before depth was recorded. Read [marks] to draw
  /// a session; this can be shorter than [reps].
  final List<RepMark> repMarks;

  /// When the count was last corrected, or null if it never was.
  final DateTime? editedAt;

  /// Whether the phone's health app took this set as a workout.
  final bool isInHealth;

  /// Longest list of marks worth keeping for one session. The server refuses
  /// more.
  static const int maximumMarks = 2000;

  /// One mark for every rep, always exactly [reps] of them.
  ///
  /// Reps the camera did not see stand at the end, as reps added by hand. A
  /// counted session from before depth was saved is the exception: the
  /// camera did see those, so they are only marked as added by hand for the
  /// part that was.
  List<RepMark> get marks {
    if (repMarks.length >= reps) return repMarks.sublist(0, reps);
    final seen = repMarks.isEmpty && source == WorkoutSource.live
        ? (reps - manualAdjustments).clamp(0, reps)
        : 0;
    return [
      ...repMarks,
      for (var rep = repMarks.length; rep < reps; rep++)
        rep < seen ? RepMark.counted : RepMark.byHand,
    ];
  }

  /// Reps in this session that nobody but the person counted.
  int get repsByHand => marks.where((mark) => mark == RepMark.byHand).length;

  /// Mean depth of the reps that were measured, or null when none were.
  int? get averageDepth {
    final depths = [
      for (final mark in marks)
        if (mark.isMeasured) mark.depth!,
    ];
    if (depths.isEmpty) return null;
    return (depths.reduce((a, b) => a + b) / depths.length).round();
  }

  /// The copy to keep when two devices hold this same session.
  ///
  /// The latest correction wins. Versions before 1.3.0 do not say when they
  /// corrected one, so without a time on either it is the copy from the
  /// [isLaterSave]. They also lose the marks and forget what is in the health
  /// app, and those are kept from whichever has them.
  WorkoutSession newerOf(WorkoutSession other, {required bool isLaterSave}) {
    final kept = isLater(editedAt, other.editedAt) ?? isLaterSave
        ? this
        : other;
    final spare = identical(kept, this) ? other : this;
    final marks = kept.repMarks.isEmpty && spare.repMarks.isNotEmpty
        ? spare.repMarks.take(kept.reps).toList()
        : null;
    final isInHealth = kept.isInHealth || spare.isInHealth;
    if (marks == null && isInHealth == kept.isInHealth) return kept;
    return kept.copyWith(repMarks: marks, isInHealth: isInHealth);
  }

  /// The same session with its count put right.
  WorkoutSession corrected({required int reps, required DateTime at}) =>
      copyWith(
        reps: reps,
        manualAdjustments: manualAdjustments + reps - this.reps,
        repMarks: repMarks.length > reps ? repMarks.sublist(0, reps) : null,
        editedAt: momentAfter(editedAt, at: at.toUtc()),
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'reps': reps,
    'source': source.name,
    'duration': duration?.inMicroseconds,
    'averageRepDuration': averageRepDuration?.inMicroseconds,
    'manualAdjustments': manualAdjustments,
    'effortScore': effortScore,
    'latestHeartRate': latestHeartRate,
    'activeCalories': activeCalories,
    if (repMarks.isNotEmpty)
      'repMarks': [
        for (final mark in repMarks.take(
          reps < maximumMarks ? reps : maximumMarks,
        ))
          mark.toPair(),
      ],
    if (editedAt != null) 'editedAt': editedAt!.toUtc().toIso8601String(),
    if (isInHealth) 'inHealth': true,
  };

  WorkoutSession copyWith({
    String? id,
    DateTime? date,
    int? reps,
    WorkoutSource? source,
    Duration? duration,
    Duration? averageRepDuration,
    int? manualAdjustments,
    int? Function()? effortScore,
    double? Function()? latestHeartRate,
    double? Function()? activeCalories,
    List<RepMark>? repMarks,
    DateTime? editedAt,
    bool? isInHealth,
  }) => WorkoutSession(
    id: id ?? this.id,
    date: date ?? this.date,
    reps: reps ?? this.reps,
    source: source ?? this.source,
    duration: duration ?? this.duration,
    averageRepDuration: averageRepDuration ?? this.averageRepDuration,
    manualAdjustments: manualAdjustments ?? this.manualAdjustments,
    effortScore: effortScore == null ? this.effortScore : effortScore(),
    latestHeartRate: latestHeartRate == null
        ? this.latestHeartRate
        : latestHeartRate(),
    activeCalories: activeCalories == null
        ? this.activeCalories
        : activeCalories(),
    repMarks: repMarks ?? this.repMarks,
    editedAt: editedAt ?? this.editedAt,
    isInHealth: isInHealth ?? this.isInHealth,
  );

  @override
  List<Object?> get props => [
    id,
    date,
    reps,
    source,
    duration,
    averageRepDuration,
    manualAdjustments,
    effortScore,
    latestHeartRate,
    activeCalories,
    repMarks,
    editedAt,
    isInHealth,
  ];
}
