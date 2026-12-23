//
//  pushlog
//  count_request.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:freezed_annotation/freezed_annotation.dart';

part 'count_request.freezed.dart';

/// Why the counting screen was opened.
@freezed
sealed class CountRequest with _$CountRequest {
  /// One of today's planned sets.
  const factory CountRequest.set({
    required int number,

    /// Reps still to go in it.
    required int target,
  }) = CountSet;

  /// Reps outside the plan.
  const factory CountRequest.extra() = CountExtra;

  /// A retest in a test week. Saved like any set, and the plan moves with
  /// it.
  const factory CountRequest.test() = CountTest;

  /// Finding a best before there is a plan. Hands back the number and saves
  /// nothing.
  const factory CountRequest.baseline() = CountBaseline;

  const CountRequest._();

  int? get target => switch (this) {
    CountSet(:final target) when target > 0 => target,
    _ => null,
  };
}
