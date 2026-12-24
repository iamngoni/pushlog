//
//  pushlog
//  rep_marks_geometry.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

/// Where each rep's mark stands along a lane.
///
/// Shared by the painter, the thing that works out which mark was tapped,
/// and the label that points at it, so the three can never disagree.
class RepMarksGeometry {
  const RepMarksGeometry({
    required this.sets,
    required this.pitch,
    required this.markWidth,
    this.setGap = 0,
  });

  /// Spreads the marks evenly across [width].
  ///
  /// Marks take a little under half of the space they are given. Past
  /// [widest] they stop growing, so a set of two reps looks like two reps
  /// and not like two walls.
  factory RepMarksGeometry.fit({
    required double width,
    required List<int> sets,
    double setGap = 0,
  }) {
    final count = sets.fold<int>(0, (total, reps) => total + reps);
    final gaps = math.max(0, sets.where((reps) => reps > 0).length - 1);
    final room = math.max(0, width - gaps * setGap).toDouble();
    if (count <= 1) {
      return RepMarksGeometry(
        sets: sets,
        pitch: 0,
        markWidth: math.min(widest, room),
        setGap: setGap,
      );
    }
    var pitch = (room - _base) / (count - 1 + _share);
    var mark = pitch * _share + _base;
    if (mark > widest) {
      mark = widest;
      pitch = (room - mark) / (count - 1);
    }
    return RepMarksGeometry(
      sets: sets,
      pitch: math.max(0, pitch),
      markWidth: math.max(0, mark),
      setGap: setGap,
    );
  }

  static const double widest = 18;
  static const double _share = 0.4;
  static const double _base = 0.45;

  /// Reps in each set, in order.
  final List<int> sets;

  /// From the left edge of one mark to the left edge of the next.
  final double pitch;

  final double markWidth;

  /// Extra space between two sets.
  final double setGap;

  int get count => sets.fold(0, (total, reps) => total + reps);

  /// Width of the marks from the first edge to the last.
  double get width => count == 0 ? 0 : xOf(count - 1) + markWidth;

  /// Left edge of the rep at [index], counted across all sets.
  double xOf(int index) {
    var gaps = 0;
    var seen = 0;
    for (final reps in sets) {
      if (reps == 0) continue;
      seen += reps;
      if (index < seen) break;
      if (seen < count) gaps++;
    }
    return index * pitch + gaps * setGap;
  }

  /// The rep nearest to [x], or null when there are none.
  int? indexAt(double x) {
    if (count == 0) return null;
    var nearest = 0;
    var distance = double.infinity;
    for (var index = 0; index < count; index++) {
      final away = (xOf(index) + markWidth / 2 - x).abs();
      if (away >= distance) break;
      nearest = index;
      distance = away;
    }
    return nearest;
  }
}
