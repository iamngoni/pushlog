//
//  pushlog
//  app_haptics.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/services.dart';

/// Taps you can feel, named for what they mean.
///
/// During a set the phone is on the floor and out of sight of anyone doing a
/// proper push-up, so these say more than the screen does.
abstract final class AppHaptics {
  /// A rep, or one step of a slider.
  static void tick() => HapticFeedback.selectionClick().ignore();

  /// A control was pressed.
  static void tap() => HapticFeedback.lightImpact().ignore();

  /// A set was saved.
  static void commit() => HapticFeedback.mediumImpact().ignore();

  /// The day is finished.
  static void celebrate() => HapticFeedback.heavyImpact().ignore();

  /// Something did not work.
  static void warn() => HapticFeedback.vibrate().ignore();
}
