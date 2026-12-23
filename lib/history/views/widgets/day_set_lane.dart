//
//  pushlog
//  day_set_lane.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_haptics.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/rep_marks.dart';
import 'package:pushlog/core/views/widgets/rep_marks_geometry.dart';
import 'package:pushlog/core/views/widgets/rep_marks_painter.dart';
import 'package:pushlog/history/models/day_pick.dart';
import 'package:pushlog/history/views/widgets/rep_callout.dart';
import 'package:pushlog/history/views/widgets/rep_words.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';

/// One set of a past day. Tap to choose it, slide along it to read each
/// rep.
class DaySetLane extends StatelessWidget {
  const DaySetLane({
    required this.session,
    required this.number,
    required this.repsBefore,
    required this.geometry,
    required this.isMarked,
    required this.picked,
    required this.onPick,
    super.key,
  });

  final WorkoutSession session;

  /// Counted from 1.
  final int number;

  /// Reps done earlier in the day, so the rep under a finger is numbered
  /// the way the day's total counts it.
  final int repsBefore;

  /// Shared by the whole day.
  final RepMarksGeometry geometry;

  /// Shows that this is the set the buttons act on.
  final bool isMarked;

  final int? picked;
  final ValueChanged<DayPick> onPick;

  static const double side = 16;
  static const double measuredHeight = 54;

  /// Marks that are all the same height say no more for being tall.
  static const double flatHeight = 27;

  bool get isMeasured => session.repMarks.any((mark) => mark.isMeasured);

  double get marksHeight => isMeasured ? measuredHeight : flatHeight;

  RepMarksGeometry get ownGeometry => RepMarksGeometry(
    sets: [session.reps],
    pitch: geometry.pitch,
    markWidth: geometry.markWidth,
  );

  void choose() => onPick(DayPick(sessionId: session.id));

  void pickRep(int rep) {
    if (rep == picked) return;
    AppHaptics.tick();
    onPick(DayPick(sessionId: session.id, rep: rep));
  }

  void pickAt(double x) {
    if (!isMeasured) return;
    final rep = ownGeometry.indexAt(x - side);
    if (rep != null) pickRep(rep);
  }

  /// The rep a screen reader moves to. With none picked, either way starts
  /// at the first.
  int repBeside(int by) =>
      ((picked ?? (by > 0 ? -1 : 1)) + by).clamp(0, session.reps - 1);

  String spokenFor(int rep, AppLocalizations l10n) =>
      repWords(session.marks[rep], repsBefore + rep + 1, l10n);

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final marks = session.marks;
    final rep = picked;
    final depth = session.averageDepth;
    final average = depth == null ? null : l10n.dayAverageDepth(depth);
    final words = rep == null ? null : spokenFor(rep, l10n);
    final fast = AppMotion.duration(context, AppMotion.fast);
    final calloutHeight = RepCallout.heightIn(context);

    return Semantics(
      container: true,
      button: true,
      selected: isMarked,
      label: l10n.daySetSpoken(number, session.reps),
      value: words ?? average,
      onTap: choose,
      increasedValue: isMeasured ? spokenFor(repBeside(1), l10n) : null,
      decreasedValue: isMeasured ? spokenFor(repBeside(-1), l10n) : null,
      onIncrease: isMeasured ? () => pickRep(repBeside(1)) : null,
      onDecrease: isMeasured ? () => pickRep(repBeside(-1)) : null,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapUp: (details) =>
            isMeasured ? pickAt(details.localPosition.dx) : choose(),
        onHorizontalDragUpdate: isMeasured
            ? (details) => pickAt(details.localPosition.dx)
            : null,
        child: ColoredBox(
          color: theme.lime,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(side, 10, side, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    AnimatedContainer(
                      duration: fast,
                      curve: AppMotion.settle,
                      padding: EdgeInsets.symmetric(
                        horizontal: isMarked ? 8 : 0,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: isMarked
                            ? theme.ink
                            : theme.ink.withValues(alpha: 0),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        l10n.setLane(number),
                        style: AppType.note(
                          isMarked ? theme.lime : theme.ink,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        average ?? l10n.addByHandValue(session.reps),
                        textAlign: TextAlign.end,
                        style: AppType.note(theme.ink2),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                AnimatedContainer(
                  duration: AppMotion.duration(context, AppMotion.base),
                  curve: AppMotion.settle,
                  height:
                      marksHeight +
                      (rep == null ? 0 : calloutHeight + RepCallout.gap),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: RepMarks.single(
                          reps: marks,
                          height: marksHeight,
                          pitch: geometry.pitch,
                          markWidth: geometry.markWidth,
                          picked: rep,
                        ),
                      ),
                      if (rep != null && words != null)
                        Positioned.fill(
                          child: RepCallout(
                            words: words,
                            x: ownGeometry.xOf(rep) + geometry.markWidth / 2,
                            markHeight: heightOf(marks[rep]),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  double heightOf(RepMark mark) => mark.isMeasured
      ? RepMarksPainter.heightOf(mark.depth!, marksHeight)
      : marksHeight / 2;
}
