//
//  pushlog
//  weight_chart_geometry.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:pushlog/weight/models/weight_week.dart';

/// Where everything on the weight chart goes.
class WeightChartGeometry {
  const WeightChartGeometry({required this.weeks, required this.pitch});

  final List<WeightWeek> weeks;

  /// Width of one week.
  final double pitch;

  static const double height = 322;

  /// The weight line keeps between these.
  static const double lineTop = 22;
  static const double lineBottom = 119;

  static const double barBase = 296;
  static const double tallestBar = 98;
  static const double weekLabel = 310;

  /// Less change than this, in grams, does not fill the height. A glass of
  /// water should not look like a landslide.
  static const int smallestRange = 1500;

  /// A best week of five reps should not reach the top either.
  static const int smallestBest = 40;

  double get width => weeks.length * pitch;

  double get barWidth => (pitch * 0.647).clamp(6, 34);

  double get bandWidth => math.min(pitch, 44);

  double xOf(int index) => (index + 0.5) * pitch;

  int indexAt(double x) =>
      (x / pitch).floor().clamp(0, math.max(0, weeks.length - 1));

  double yOf(int grams) {
    final range = WeightWeek.rangeOf(weeks);
    if (range == null) return lineTop;
    final spread = math.max(range.high - range.low, smallestRange);
    final middle = (range.high + range.low) / 2;
    final top = middle + spread / 2;
    return lineTop + (top - grams) / spread * (lineBottom - lineTop);
  }

  double barOf(int reps) {
    if (reps <= 0) return 0;
    final best = weeks.map((week) => week.reps).fold(smallestBest, math.max);
    return math.max(6, tallestBar * reps / best);
  }
}
