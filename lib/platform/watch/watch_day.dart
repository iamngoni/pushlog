//
//  pushlog
//  watch_day.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:freezed_annotation/freezed_annotation.dart';

part 'watch_day.freezed.dart';
part 'watch_day.g.dart';

/// A session coming up, so the watch can turn to the right day at midnight
/// without the phone.
@freezed
abstract class WatchDay with _$WatchDay {
  const factory WatchDay({
    /// `2026-08-28`
    required String day,
    required int sets,
    required int repsPerSet,
  }) = _WatchDay;

  factory WatchDay.fromJson(Map<String, dynamic> json) =>
      _$WatchDayFromJson(json);
}
