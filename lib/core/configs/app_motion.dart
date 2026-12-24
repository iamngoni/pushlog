//
//  pushlog
//  app_motion.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';

/// How long things take, and how they move.
///
/// Pushlog animates to explain a change, never to decorate one. Every
/// duration goes through [AppMotion.duration], so someone who has asked
/// their phone to reduce motion gets the same screens without it.
abstract final class AppMotion {
  /// A control settling under a finger.
  static const Duration instant = Duration(milliseconds: 110);

  /// Small swaps: a switch, a tab, a label.
  static const Duration fast = Duration(milliseconds: 160);

  /// The default. A mark growing, a lane filling.
  static const Duration base = Duration(milliseconds: 220);

  /// Anything crossing a large part of the screen.
  static const Duration slow = Duration(milliseconds: 320);

  /// A finished day turning lime.
  static const Duration deliberate = Duration(milliseconds: 480);

  static const Duration noticeShort = Duration(milliseconds: 2800);

  /// For a notice that carries a button worth reading.
  static const Duration noticeLong = Duration(milliseconds: 4600);

  static const Curve enter = Curves.easeOutQuart;
  static const Curve settle = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve standard = Curves.easeInOutCubic;

  static Duration duration(BuildContext context, Duration value) =>
      isReduced(context) ? Duration.zero : value;

  static bool isReduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);
}
