//
//  pushlog
//  app_layout.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Measurements shared by every page.
abstract final class AppLayout {
  /// Space between the content and the edge of the phone.
  static const double side = 20;

  /// On a tablet, or a phone on its side, pages keep to a column this wide
  /// instead of stretching a set of push-ups across the whole screen.
  static const double maxWidth = 520;

  static const double header = 46;

  /// Space over the first thing on a page when the phone asks for none, as
  /// it does when it is on its side.
  static const double leastTop = 10;
  static const double tabBar = 67;

  /// Smallest thing a thumb should have to hit.
  static const double minTapTarget = 44;

  /// Space under the last thing on a page.
  ///
  /// The bar at the foot of a phone is thin, so [into] lets the page come a
  /// little closer to it than the phone asks for. With no bar, or with the
  /// keyboard up, there is still [least].
  static double bottomInset(
    BuildContext context, {
    double least = 14,
    double into = 4,
  }) {
    final asked = MediaQuery.paddingOf(context).bottom;
    // Anything this tall holds Android's three buttons, and they need it all.
    if (asked > 40) return asked + least / 2;
    return math.max(least, asked - into);
  }
}
