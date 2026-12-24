//
//  pushlog
//  set_row.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/fill_clipper.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/today/models/set_lane.dart';
import 'package:pushlog/today/views/widgets/set_face.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// One set: its number, its reps, and how far along it is.
///
/// Drawn twice, once empty and once full, with the full one cut off at the
/// last rep. Words that sit across the edge change colour exactly there.
class SetRow extends StatelessWidget {
  const SetRow({
    required this.lane,
    required this.marks,
    required this.filled,
    required this.fillWidth,
    required this.duration,
    this.hint,
    super.key,
  });

  final SetLane lane;
  final List<RepMark> marks;

  /// Reps in the set, including any about to be added.
  final int filled;

  final double fillWidth;
  final Duration duration;

  /// How to use the handle, when there is no room beside it.
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final finishedAt = lane.finishedAt;
    final clock = finishedAt == null ? null : formatClock(context, finishedAt);
    final fact = clock ?? l10n.progressOf(filled, lane.target);

    SetFace face({required bool isFilled}) => SetFace(
      title: l10n.setNumber(lane.number),
      fact: fact,
      hint: hint,
      marks: marks,
      isFilled: isFilled,
    );

    return Semantics(
      container: true,
      label: clock == null
          ? l10n.setSpoken(lane.number, filled, lane.target)
          : l10n.setSpokenDone(lane.number, lane.target, clock),
      excludeSemantics: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          face(isFilled: false),
          TweenAnimationBuilder<double>(
            tween: Tween(end: fillWidth),
            duration: duration,
            curve: AppMotion.settle,
            builder: (context, width, child) => ClipRect(
              clipper: FillClipper(width),
              child: child,
            ),
            child: face(isFilled: true),
          ),
        ],
      ),
    );
  }
}
