//
//  pushlog
//  health_app.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/foundation.dart';
import 'package:pushlog/l10n/l10n.dart';

/// What the phone calls the place workouts are kept.
String healthAppName(AppLocalizations l10n) =>
    defaultTargetPlatform == TargetPlatform.android
    ? l10n.healthConnect
    : l10n.appleHealth;
