//
//  pushlog
//  weight_pattern.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pushlog/weight/models/weight_math.dart';
import 'package:pushlog/weight/models/weight_week.dart';

part 'weight_pattern.freezed.dart';

/// What can fairly be said about someone's reps and weight together.
@freezed
abstract class WeightPattern with _$WeightPattern {
  const factory WeightPattern({
    /// Weeks with both reps and a weigh-in. The rest say nothing.
    required int weeks,

    /// Pearson's r, from -1 to 1. Null until there are [fewestWeeks], or
    /// when either side never changed.
    double? coefficient,
  }) = _WeightPattern;

  const WeightPattern._();

  factory WeightPattern.of(Iterable<WeightWeek> weeks) {
    final both = [
      for (final week in weeks)
        if (week.hasBoth) week,
    ];
    return WeightPattern(
      weeks: both.length,
      coefficient: both.length < fewestWeeks
          ? null
          : pearson(
              [for (final week in both) week.reps.toDouble()],
              [for (final week in both) week.grams!.toDouble()],
            ),
    );
  }

  static const int fewestWeeks = 4;

  /// Anything weaker is as likely to be chance.
  static const double noticeable = 0.3;

  bool get weighsLess => (coefficient ?? 0) <= -noticeable;

  bool get weighsMore => (coefficient ?? 0) >= noticeable;
}
