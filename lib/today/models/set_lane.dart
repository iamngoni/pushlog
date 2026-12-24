//
//  pushlog
//  set_lane.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pushlog/workout/models/data/day_log.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

part 'set_lane.freezed.dart';

/// One planned set, and the reps that have gone into it so far.
@freezed
abstract class SetLane with _$SetLane {
  const factory SetLane({
    /// Counted from 1, the way people say it.
    required int number,
    required int target,
    @Default(<RepMark>[]) List<RepMark> done,

    /// When its last rep was saved. Null until the set is full.
    DateTime? finishedAt,
  }) = _SetLane;

  const SetLane._();

  bool get isDone => done.length >= target;
  bool get isStarted => done.isNotEmpty;
  int get left => target - done.length;

  /// Every rep in the set, with the ones still to go as empty places.
  List<RepMark> get marks => [
    ...done,
    for (var rep = done.length; rep < target; rep++) RepMark.toGo,
  ];

  /// Pours a day's reps into its planned sets, first to last.
  ///
  /// It does not matter how they were done. Twenty reps in one go finish a
  /// set of 14 and put 6 towards the next, because the plan asks for reps
  /// and not for a rhythm.
  static List<SetLane> pour(
    DayLog log, {
    required int sets,
    required int repsPerSet,
  }) {
    final marks = <RepMark>[];
    final savedAt = <DateTime>[];
    for (final session in log.sessions) {
      for (final mark in session.marks) {
        marks.add(mark);
        savedAt.add(session.date);
      }
    }
    return [
      for (var set = 0; set < sets; set++)
        SetLane(
          number: set + 1,
          target: repsPerSet,
          done: marks.skip(set * repsPerSet).take(repsPerSet).toList(),
          finishedAt: marks.length >= (set + 1) * repsPerSet
              ? savedAt[(set + 1) * repsPerSet - 1]
              : null,
        ),
    ];
  }

  /// Reps done after every planned set was full.
  static List<RepMark> extras(
    DayLog log, {
    required int sets,
    required int repsPerSet,
  }) => log.marks.skip(sets * repsPerSet).toList();
}
