//
//  pushlog
//  name_spot.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

/// Where a name goes on someone's lane.
class NameSpot {
  const NameSpot({
    required this.left,
    required this.width,
    required this.isInside,
  });

  /// In the coloured part when the name fits there, and next to it when it
  /// does not. A name too long for either goes where there is more room.
  factory NameSpot.of({
    required double name,
    required double filled,
    required double lane,
  }) {
    final inside = math.max<double>(0, filled - edge * 2);
    final start = filled == 0 ? edge : filled + gap;
    final beside = math.max<double>(0, lane - start);
    final isInside = name <= inside || (name > beside && inside >= beside);
    return NameSpot(
      left: isInside ? edge : math.min(start, lane),
      width: isInside ? inside : beside,
      isInside: isInside,
    );
  }

  /// Kept clear at both ends of the colour.
  static const double edge = 10;

  /// Between the end of the colour and a name next to it.
  static const double gap = 8;

  final double left;

  /// The most the name can take.
  final double width;

  final bool isInside;
}
