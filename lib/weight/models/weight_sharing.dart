//
//  pushlog
//  weight_sharing.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:pushlog/weight/models/data/weight_settings.dart';

/// How much of someone's weight their friends can see.
enum WeightSharing {
  nothing,
  change,
  changeAndWeight;

  factory WeightSharing.of(WeightSettings settings) {
    if (!settings.shareProgress) return nothing;
    return settings.shareLatestWeight ? changeAndWeight : change;
  }

  WeightSettings applyTo(WeightSettings settings) => settings.copyWith(
    shareProgress: this != nothing,
    shareLatestWeight: this == changeAndWeight,
  );
}
