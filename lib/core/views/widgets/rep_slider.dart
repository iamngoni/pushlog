//
//  pushlog
//  rep_slider.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_haptics.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/views/widgets/fill_clipper.dart';
import 'package:pushlog/core/views/widgets/rep_marks_geometry.dart';
import 'package:pushlog/core/views/widgets/rep_marks_painter.dart';
import 'package:pushlog/core/views/widgets/rep_slider_scale.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// Picks a number of reps by sliding along that many marks.
///
/// Reaching the far end and letting go doubles the scale, so a best of 90
/// takes two slides, and nobody else has to look past 60.
class RepSlider extends StatefulWidget {
  const RepSlider({
    required this.reps,
    required this.onChanged,
    required this.label,
    this.minimum = 1,
    this.maximum = 999,
    this.isDone = false,
    super.key,
  });

  final int reps;
  final ValueChanged<int> onChanged;

  /// What is being chosen, for a screen reader.
  final String label;

  final int minimum;
  final int maximum;

  /// Lime when these reps have been done. A guess about them stays grey.
  final bool isDone;

  static const double height = 136;
  static const double side = 16;

  /// Reps along the slider before it has been stretched.
  static const int shortest = 60;

  @override
  State<RepSlider> createState() => _RepSliderState();
}

class _RepSliderState extends State<RepSlider> {
  late final ValueNotifier<int> scale = ValueNotifier(scaleFor(widget.reps));

  double grip = 0;

  /// The first scale with room to move past [reps].
  int scaleFor(int reps) {
    var length = RepSlider.shortest;
    while (reps >= length && length < widget.maximum) {
      length *= 2;
    }
    return math.min(length, widget.maximum);
  }

  RepMarksGeometry marksFor(double width) => RepMarksGeometry.fit(
    width: width - RepSlider.side * 2,
    sets: [scale.value],
  );

  double edgeFor(double width) {
    final marks = marksFor(width);
    final reps = math.min(widget.reps, scale.value);
    if (reps <= 0) return 0;
    if (reps >= scale.value) return width;
    return RepSlider.side +
        (marks.xOf(reps - 1) + marks.markWidth + marks.xOf(reps)) / 2;
  }

  void change(int reps) {
    final next = reps.clamp(widget.minimum, widget.maximum);
    if (next == widget.reps) return;
    AppHaptics.tick();
    widget.onChanged(next);
  }

  void slideTo(double x, double width) {
    final marks = marksFor(width);
    if (marks.pitch == 0) return;
    final along = x - grip - RepSlider.side - marks.markWidth / 2;
    change(math.min((along / marks.pitch).floor() + 1, scale.value));
  }

  void onStart(double x, double width) {
    final edge = edgeFor(width);
    final isOnHandle = x >= edge - 50 && x <= edge + 54;
    grip = isOnHandle ? x - edge : 0;
    slideTo(x, width);
  }

  void settle() => scale.value = scaleFor(widget.reps);

  @override
  void didUpdateWidget(RepSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Set from outside, by a camera test for one.
    if (widget.reps > scale.value) settle();
  }

  @override
  void dispose() {
    scale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final reps = widget.reps;

    return Semantics(
      container: true,
      slider: true,
      label: widget.label,
      value: l10n.addByHandValue(reps),
      increasedValue: l10n.addByHandValue(math.min(reps + 1, widget.maximum)),
      decreasedValue: l10n.addByHandValue(math.max(reps - 1, widget.minimum)),
      onIncrease: reps < widget.maximum ? () => change(reps + 1) : null,
      onDecrease: reps > widget.minimum ? () => change(reps - 1) : null,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: (details) {
              grip = 0;
              slideTo(details.localPosition.dx, width);
              settle();
            },
            onHorizontalDragStart: (details) =>
                onStart(details.localPosition.dx, width),
            onHorizontalDragUpdate: (details) =>
                slideTo(details.localPosition.dx, width),
            onHorizontalDragEnd: (_) => settle(),
            onHorizontalDragCancel: settle,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.block),
              child: ColoredBox(
                color: theme.slot,
                child: SizedBox(
                  height: RepSlider.height,
                  child: ValueListenableBuilder<int>(
                    valueListenable: scale,
                    builder: (context, length, _) {
                      final marks = marksFor(width);
                      final edge = edgeFor(width);
                      final tens = length > RepSlider.shortest ? 20 : 10;
                      final every = length > RepSlider.shortest * 2
                          ? length ~/ 6
                          : tens;
                      final duration = AppMotion.duration(
                        context,
                        AppMotion.instant,
                      );
                      RepSliderScale scaleIn(Color color) => RepSliderScale(
                        marks: marks,
                        length: length,
                        every: every,
                        side: RepSlider.side,
                        color: color,
                      );
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          scaleIn(theme.ink2),
                          // The same numbers again on the filled part, so
                          // one that sits across the edge changes colour
                          // exactly there.
                          TweenAnimationBuilder<double>(
                            tween: Tween(end: edge),
                            duration: duration,
                            builder: (context, filled, child) => ClipRect(
                              clipper: FillClipper(filled),
                              child: child,
                            ),
                            child: ColoredBox(
                              color: widget.isDone ? theme.lime : theme.other,
                              child: scaleIn(
                                widget.isDone ? theme.onLime2 : theme.ink2,
                              ),
                            ),
                          ),
                          Positioned(
                            left: RepSlider.side,
                            bottom: 0,
                            child: CustomPaint(
                              size: Size(marks.width, 84),
                              painter: RepMarksPainter(
                                reps: [
                                  for (var rep = 0; rep < length; rep++)
                                    if (rep >= reps)
                                      RepMark.toGo
                                    else if (widget.isDone)
                                      RepMark.byHand
                                    else
                                      RepMark.counted,
                                ],
                                geometry: marks,
                                color: theme.otherMark,
                                byHandColor: theme.hand,
                                toGoColor: theme.slotMark,
                                flatHeight: 0.7,
                              ),
                            ),
                          ),
                          AnimatedPositioned(
                            duration: duration,
                            left: math.min(edge, width - 38),
                            top: 62,
                            child: Container(
                              width: 38,
                              height: 50,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: theme.act,
                                borderRadius: const BorderRadius.horizontal(
                                  right: Radius.circular(14),
                                ),
                              ),
                              child: Icon(
                                AppIcons.slide,
                                size: 18,
                                color: theme.onAct,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
