//
//  pushlog
//  earlier_days.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:freezed_annotation/freezed_annotation.dart';

part 'earlier_days.freezed.dart';
part 'earlier_days.g.dart';

/// The days a plan asked for before someone changed them.
///
/// Going from three days a week to five changes what comes next. It must not
/// turn the weeks already done into weeks with two sessions missing.
@freezed
abstract class EarlierDays with _$EarlierDays {
  const factory EarlierDays({
    /// The first day they no longer hold for.
    required DateTime until,

    /// 1 for Monday to 7 for Sunday.
    required List<int> weekdays,
  }) = _EarlierDays;

  factory EarlierDays.fromJson(Map<String, dynamic> json) =>
      _$EarlierDaysFromJson(json);
}
