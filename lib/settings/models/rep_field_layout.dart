//
//  pushlog
//  rep_field_layout.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

/// How to fit every rep someone has ever done into one block.
///
/// Marks start out large. As the reps add up they get smaller, then the
/// block gets taller, then they get smaller again. Past [shown] reps only
/// the newest are drawn, and the page says so.
class RepFieldLayout {
  const RepFieldLayout({
    required this.pitch,
    required this.perRow,
    required this.rows,
    required this.shown,
  });

  factory RepFieldLayout.of({required int reps, required double width}) {
    if (reps <= 0 || width <= 0) {
      return const RepFieldLayout(pitch: widest, perRow: 0, rows: 0, shown: 0);
    }
    for (final (height, narrowest) in const [
      (150.0, 2.2),
      (260.0, narrowestEver),
    ]) {
      final most = height == 150 ? widest : 2.2;
      for (var pitch = most; pitch >= narrowest; pitch *= 0.985) {
        final layout = RepFieldLayout._fill(reps, width, pitch);
        if (layout.height <= height) return layout;
      }
    }
    final smallest = RepFieldLayout._fill(reps, width, narrowestEver);
    final rows = (260 / smallest.rowPitch).floor();
    return RepFieldLayout(
      pitch: narrowestEver,
      perRow: smallest.perRow,
      rows: rows,
      shown: math.min(reps, rows * smallest.perRow),
    );
  }

  factory RepFieldLayout._fill(int reps, double width, double pitch) {
    final perRow = math.max(
      1,
      ((width - pitch * markShare) / pitch).floor() + 1,
    );
    return RepFieldLayout(
      pitch: pitch,
      perRow: perRow,
      rows: (reps / perRow).ceil(),
      shown: reps,
    );
  }

  static const double widest = 3.93;
  static const double narrowestEver = 1.3;
  static const double markShare = 0.46;

  final double pitch;
  final int perRow;
  final int rows;

  /// How many reps have a place. Fewer than were asked for only once they
  /// would be too small to see.
  final int shown;

  double get markWidth => pitch * markShare;
  double get rowPitch => pitch * 2.9;
  double get rowHeight => pitch * 2.3;
  double get height => rows == 0 ? 0 : (rows - 1) * rowPitch + rowHeight;
}
