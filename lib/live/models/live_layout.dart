//
//  pushlog
//  live_layout.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:pushlog/core/configs/app_layout.dart';

/// Where everything on the counting screen goes.
///
/// Worked out rather than left to a column, because the rings are drawn
/// around the middle of the number and run off the edges of the phone.
class LiveLayout {
  const LiveLayout({
    required this.readings,
    required this.figure,
    required this.words,
    required this.marks,
    required this.buttons,
    required this.tapArea,
    required this.scale,
  });

  factory LiveLayout.of(Size size, {required EdgeInsets padding}) {
    if (size.width > size.height && size.height < leastHeight) {
      return LiveLayout.onItsSide(size, padding: padding);
    }
    final width = math.min(size.width, AppLayout.maxWidth);
    final left = (size.width - width) / 2 + AppLayout.side;
    final right = left + width - AppLayout.side * 2;

    final marksHeight = (size.height * 0.082).clamp(28.0, 84.0);
    final gap = (size.height * 0.032).clamp(8.0, 32.0);
    final buttonsTop =
        size.height - math.max(padding.bottom, 12) - 4 - buttonHeight;
    final marksTop = buttonsTop - gap - marksHeight;
    final wordsTop = marksTop - gap * 0.35 - wordsHeight;
    final readingsTop = math.max(padding.top, AppLayout.leastTop) + 5;
    final figureTop = readingsTop + readingsHeight;
    final room = math.max(40, wordsTop - figureTop).toDouble();

    return LiveLayout(
      readings: Rect.fromLTRB(
        left,
        readingsTop,
        right,
        readingsTop + readingsHeight,
      ),
      figure: Rect.fromLTRB(
        left,
        figureTop + room * 0.124,
        right,
        figureTop + room * 0.972,
      ),
      words: Rect.fromLTRB(left, wordsTop, right, wordsTop + wordsHeight),
      marks: Rect.fromLTRB(left, marksTop, right, marksTop + marksHeight),
      buttons: Rect.fromLTRB(
        left,
        buttonsTop,
        right,
        buttonsTop + buttonHeight,
      ),
      tapArea: Rect.fromLTRB(0, 0, size.width, buttonsTop - gap / 2),
      scale: math.min(width / drawnWidth, room / drawnRoom),
    );
  }

  /// A phone on its side. The number is what gets read from the floor, so it
  /// takes one half to itself and everything else shares the other.
  factory LiveLayout.onItsSide(Size size, {required EdgeInsets padding}) {
    final left = math.max(padding.left, AppLayout.side);
    final right = size.width - math.max(padding.right, AppLayout.side);
    final top = math.max(padding.top, AppLayout.leastTop) + 5;
    final bottom = size.height - math.max(padding.bottom, 12) - 4;
    final middle = left + (right - left) * 0.46;
    final start = middle + AppLayout.side;

    final height = bottom - top;
    final gap = (height * 0.05).clamp(8.0, 20.0);
    final buttonsTop = bottom - buttonHeight;
    final marksHeight = (height * 0.18).clamp(28.0, 84.0);
    final marksTop = buttonsTop - gap - marksHeight;
    final readingsBottom = top + readingsHeight;
    final wordsTop = math.max(
      readingsBottom,
      (readingsBottom + marksTop - wordsHeight) / 2,
    );

    return LiveLayout(
      readings: Rect.fromLTRB(start, top, right, readingsBottom),
      figure: Rect.fromLTRB(left, top, middle, bottom),
      words: Rect.fromLTRB(start, wordsTop, right, wordsTop + wordsHeight),
      marks: Rect.fromLTRB(start, marksTop, right, marksTop + marksHeight),
      buttons: Rect.fromLTRB(start, buttonsTop, right, bottom),
      tapArea: Offset.zero & size,
      scale: math.min((middle - left) / drawnWidth, height / drawnRoom),
    );
  }

  /// Shorter than this there is no room to stack everything in one column.
  static const double leastHeight = 560;

  static const double readingsHeight = 44;
  static const double wordsHeight = 66;
  static const double buttonHeight = 64;

  /// The screen this was drawn on.
  static const double drawnWidth = 402;
  static const double drawnRoom = 485;

  /// Width of the disc with arms straight.
  static const double restingDisc = 200;

  /// How much larger a face has to get for a rep to count.
  static const double deepEnough = 1.45;

  final Rect readings;
  final Rect figure;
  final Rect words;
  final Rect marks;
  final Rect buttons;

  /// Where a tap counts, when the person is doing the counting.
  final Rect tapArea;

  final double scale;

  /// Width of the ring the disc has to fill.
  double get ring => restingDisc * deepEnough * scale;

  /// Width of the disc for a face [closeness] times its size at the top.
  double discFor(double closeness) =>
      restingDisc * scale * closeness.clamp(0.4, deepEnough);
}
