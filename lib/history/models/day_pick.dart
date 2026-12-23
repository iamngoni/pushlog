//
//  pushlog
//  day_pick.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:freezed_annotation/freezed_annotation.dart';

part 'day_pick.freezed.dart';

/// What someone has their finger on in a day: a set, and maybe one rep of
/// it.
@freezed
abstract class DayPick with _$DayPick {
  const factory DayPick({
    required String sessionId,

    /// Counted from 0 within the set.
    int? rep,
  }) = _DayPick;
}
