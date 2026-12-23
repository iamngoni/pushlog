//
//  pushlog
//  depth_change.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pushlog/workout/models/data/day_log.dart';

part 'depth_change.freezed.dart';

/// Whether someone's push-ups got shallower as they tired, and where.
@freezed
abstract class DepthChange with _$DepthChange {
  const factory DepthChange({
    /// The set it shows most in, counted from 1.
    required int set,

    /// Mean depth over the first and the last few reps of that set.
    required int from,
    required int to,
  }) = _DepthChange;

  const DepthChange._();

  /// Null when too little was measured to say anything.
  static DepthChange? of(DayLog log) {
    DepthChange? widest;
    for (final (index, session) in log.sessions.indexed) {
      final depths = [
        for (final mark in session.marks)
          if (mark.isMeasured) mark.depth!,
      ];
      if (depths.length < fewestReps) continue;
      final few = math.max(1, depths.length ~/ 4);
      final change = DepthChange(
        set: index + 1,
        from: _mean(depths.take(few)),
        to: _mean(depths.skip(depths.length - few)),
      );
      if (widest == null || change.drop > widest.drop) widest = change;
    }
    return widest;
  }

  /// A shorter set says more about its first rep than about tiring.
  static const int fewestReps = 5;

  /// Less than this is how a face moves, not how a body does.
  static const int worthSaying = 8;

  int get drop => from - to;

  bool get isShallower => drop >= worthSaying;

  bool get isSteady => drop.abs() < worthSaying;

  static int _mean(Iterable<int> values) =>
      (values.reduce((a, b) => a + b) / values.length).round();
}
