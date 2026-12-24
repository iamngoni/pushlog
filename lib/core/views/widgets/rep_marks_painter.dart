//
//  pushlog
//  rep_marks_painter.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/views/widgets/rep_marks_geometry.dart';
import 'package:pushlog/workout/models/data/rep_kind.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// Draws one mark for every rep.
///
/// A measured rep is as tall as it was deep, with a slanted top. A rep added
/// by hand, or counted before depth was saved, is flat and always the same
/// height, because its depth is not known. A rep still to go is a tick on
/// the floor.
class RepMarksPainter extends CustomPainter {
  RepMarksPainter({
    required this.reps,
    required this.geometry,
    required this.color,
    required this.byHandColor,
    required this.toGoColor,
    this.flatHeight = 0.5,
    this.tickHeight = 4,
    this.picked,
    this.pickedColor,
    this.newest,
    this.newestColor,
    this.growth,
  }) : super(repaint: growth);

  static const double _slant = 0.62;

  /// The shallowest rep that counts still stands this much of the full
  /// height, so it reads as a rep and not as a tick.
  static const double _floor = 0.22;

  final List<RepMark> reps;
  final RepMarksGeometry geometry;
  final Color color;
  final Color byHandColor;
  final Color toGoColor;

  /// Share of the height given to a rep of unknown depth.
  final double flatHeight;

  final double tickHeight;

  /// Index of the rep the person has tapped.
  final int? picked;
  final Color? pickedColor;

  /// Index of the rep happening right now, drawn in [newestColor].
  final int? newest;
  final Color? newestColor;

  /// Runs from 0 to 1 as the last finished rep rises out of the floor.
  final Animation<double>? growth;

  /// How tall a rep of this depth stands inside [height].
  static double heightOf(int depth, double height) {
    const shallowest = RepMark.shallowest;
    const deepest = RepMark.deepest;
    final share =
        (depth.clamp(shallowest, deepest) - shallowest) /
        (deepest - shallowest);
    return height * (_floor + (1 - _floor) * share);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paths = <Color, Path>{};
    final lastDone = reps.lastIndexWhere((rep) => rep.kind != RepKind.toGo);

    for (var index = 0; index < reps.length; index++) {
      final rep = reps[index];
      var height = tickHeight;
      var slant = 0.0;
      var paint = toGoColor;

      switch (rep.kind) {
        case RepKind.measured:
          height = heightOf(rep.depth ?? RepMark.shallowest, size.height);
          slant = math.min(geometry.markWidth * _slant, height * 0.6);
          paint = color;
        case RepKind.counted:
          height = size.height * flatHeight;
          paint = color;
        case RepKind.byHand:
          height = size.height * flatHeight;
          paint = byHandColor;
        case RepKind.toGo:
          break;
      }
      if (index == lastDone && growth != null) {
        height = math.max(tickHeight, height * growth!.value);
        slant = math.min(slant, height * 0.6);
      }
      if (index == newest) paint = newestColor ?? paint;
      if (index == picked) paint = pickedColor ?? paint;

      final left = geometry.xOf(index);
      final right = left + geometry.markWidth;
      paths.putIfAbsent(paint, Path.new).addPolygon([
        Offset(left, size.height),
        Offset(left, size.height - height + slant),
        Offset(right, size.height - height),
        Offset(right, size.height),
      ], true);
    }

    for (final MapEntry(key: color, value: path) in paths.entries) {
      canvas.drawPath(path, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(RepMarksPainter oldDelegate) =>
      oldDelegate.reps != reps ||
      oldDelegate.geometry.pitch != geometry.pitch ||
      oldDelegate.geometry.markWidth != geometry.markWidth ||
      oldDelegate.color != color ||
      oldDelegate.byHandColor != byHandColor ||
      oldDelegate.toGoColor != toGoColor ||
      oldDelegate.flatHeight != flatHeight ||
      oldDelegate.tickHeight != tickHeight ||
      oldDelegate.picked != picked ||
      oldDelegate.newest != newest ||
      oldDelegate.growth != growth;
}
