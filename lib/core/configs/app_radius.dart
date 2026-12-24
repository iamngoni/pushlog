//
//  pushlog
//  app_radius.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

/// Corner sizes, from the largest surface to the smallest.
abstract final class AppRadius {
  static const double sheet = 34;

  /// The block that holds a day's sets.
  static const double block = 24;

  /// Buttons on the counting screen, which are taller than the rest.
  static const double floorButton = 20;

  static const double button = 18;
  static const double mediumButton = 16;
  static const double smallButton = 14;

  /// Lanes, largest to smallest.
  static const double lane = 12;
  static const double laneMedium = 11;
  static const double laneSmall = 8;
  static const double laneTiny = 6;
}
