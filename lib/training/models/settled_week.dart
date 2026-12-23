//
//  pushlog
//  settled_week.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:freezed_annotation/freezed_annotation.dart';

part 'settled_week.freezed.dart';
part 'settled_week.g.dart';

/// A week of the plan that is over, as it was set at the time.
///
/// Raising a target changes what comes next. It must not rewrite what was
/// asked for in week one.
@freezed
abstract class SettledWeek with _$SettledWeek {
  const factory SettledWeek({
    required int sets,
    required int repsPerSet,
    required int capacity,
  }) = _SettledWeek;

  factory SettledWeek.fromJson(Map<String, dynamic> json) =>
      _$SettledWeekFromJson(json);
}
