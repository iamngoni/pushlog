//
//  pushlog
//  sets_block.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_haptics.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/today/models/set_lane.dart';
import 'package:pushlog/today/views/widgets/adding_reps.dart';
import 'package:pushlog/today/views/widgets/set_row.dart';
import 'package:pushlog/today/views/widgets/slide_handle.dart';

/// Today's sets, stacked, and the handle that adds reps by hand.
///
/// The handle follows a finger anywhere on the block, down into the next set
/// too, so three sets done away from the phone take one slide and not three.
/// Tapping an empty place fills up to it, and tapping the handle adds one.
class SetsBlock extends StatefulWidget {
  const SetsBlock({
    required this.lanes,
    required this.adding,
    required this.onAddingChanged,
    this.rowHeight = 88,
    super.key,
  });

  final List<SetLane> lanes;
  final int adding;
  final ValueChanged<int> onAddingChanged;
  final double rowHeight;

  static const double gap = 3;
  static const double side = 16;

  static double heightFor(int sets, double rowHeight) =>
      sets * rowHeight + math.max(0, sets - 1) * gap;

  @override
  State<SetsBlock> createState() => _SetsBlockState();
}

class _SetsBlockState extends State<SetsBlock> {
  /// From the edge of the colour to the finger holding the handle, so the
  /// handle does not jump when it is picked up.
  double grip = 0;

  AddingReps get adding =>
      AddingReps(lanes: widget.lanes, adding: widget.adding);

  void change(int reps) {
    if (reps == widget.adding) return;
    AppHaptics.tick();
    widget.onAddingChanged(reps);
  }

  int setAt(double y) => (y / (widget.rowHeight + SetsBlock.gap)).floor().clamp(
    0,
    widget.lanes.length - 1,
  );

  double edgeFor(double width) => adding.fillWidth(
    adding.filledIn(adding.activeSet),
    width: width,
    side: SetsBlock.side,
  );

  bool isOnHandle(Offset at, double width) =>
      setAt(at.dy) == adding.activeSet &&
      at.dx >= edgeFor(width) - 14 &&
      at.dx <= edgeFor(width) + SlideHandle.widthOf(widget.adding) + 14;

  void slideTo(Offset at, double width) => change(
    adding.addingUpTo(
      at.dx - grip,
      index: setAt(at.dy),
      width: width,
      side: SetsBlock.side,
    ),
  );

  void onSlideStart(Offset at, double width) {
    grip = isOnHandle(at, width) ? at.dx - edgeFor(width) : 0;
    slideTo(at, width);
  }

  void onTap(Offset at, double width) {
    final now = adding;
    // The hint is part of the handle: both read as "put one more in".
    final isOnHint =
        widget.adding == 0 &&
        setAt(at.dy) == now.activeSet &&
        at.dx >= edgeFor(width) - 14 &&
        at.dy % (widget.rowHeight + SetsBlock.gap) < widget.rowHeight * 0.8;
    if (isOnHint || isOnHandle(at, width)) {
      change(math.min(widget.adding + 1, now.room));
      return;
    }
    change(
      now.addingUpTo(
        at.dx,
        index: setAt(at.dy),
        width: width,
        side: SetsBlock.side,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final state = adding;
    final isAdding = state.adding > 0;
    final rowHeight = widget.rowHeight;
    final step = rowHeight + SetsBlock.gap;
    // Close behind a finger, unhurried when a set is being saved.
    final duration = AppMotion.duration(
      context,
      isAdding ? AppMotion.instant : AppMotion.slow,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final edge = edgeFor(width);
        final handle = SlideHandle.sizeOf(state.adding);
        final handleLeft = math.min(edge, width - handle.width);
        final rowTop = state.activeSet * step;
        final hintHasRoom = edge + handle.width + 150 < width;
        final sumFits = edge > 64;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapUp: (details) => onTap(details.localPosition, width),
          onHorizontalDragStart: (details) =>
              onSlideStart(details.localPosition, width),
          onHorizontalDragUpdate: (details) =>
              slideTo(details.localPosition, width),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.block),
            child: SizedBox(
              height: SetsBlock.heightFor(widget.lanes.length, rowHeight),
              child: Stack(
                children: [
                  for (final (index, lane) in widget.lanes.indexed)
                    Positioned(
                      left: 0,
                      right: 0,
                      top: index * step,
                      height: rowHeight,
                      child: SetRow(
                        lane: lane,
                        marks: state.marksIn(index),
                        filled: state.filledIn(index),
                        fillWidth: state.fillWidth(
                          state.filledIn(index),
                          width: width,
                          side: SetsBlock.side,
                        ),
                        hint:
                            index == state.activeSet &&
                                !isAdding &&
                                !hintHasRoom
                            ? l10n.slideToAdd
                            : null,
                        duration: duration,
                      ),
                    ),
                  if (isAdding)
                    AnimatedPositioned(
                      duration: duration,
                      top: rowTop + rowHeight * 0.41,
                      left: sumFits ? null : handleLeft + handle.width + 10,
                      right: sumFits ? width - handleLeft + 10 : null,
                      child: ExcludeSemantics(
                        child: BigNumber(
                          '+${state.adding}',
                          size: 26,
                          color: sumFits ? theme.onLime : theme.ink,
                        ),
                      ),
                    )
                  else if (hintHasRoom)
                    AnimatedPositioned(
                      duration: duration,
                      top: rowTop + rowHeight * 0.386,
                      left: handleLeft + handle.width + 12,
                      height: handle.height,
                      child: ExcludeSemantics(
                        child: Center(
                          child: Text(
                            l10n.slideToAdd,
                            maxLines: 1,
                            style: AppType.note(theme.ink2),
                          ),
                        ),
                      ),
                    ),
                  AnimatedPositioned(
                    duration: duration,
                    left: handleLeft,
                    top: rowTop + rowHeight * (isAdding ? 0.34 : 0.386),
                    child: Semantics(
                      container: true,
                      slider: true,
                      label: l10n.addByHand,
                      value: l10n.addByHandValue(state.adding),
                      increasedValue: l10n.addByHandValue(
                        math.min(state.adding + 1, state.room),
                      ),
                      decreasedValue: l10n.addByHandValue(
                        math.max(state.adding - 1, 0),
                      ),
                      onIncrease: state.adding < state.room
                          ? () => change(state.adding + 1)
                          : null,
                      onDecrease: isAdding
                          ? () => change(state.adding - 1)
                          : null,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: AppLayout.minTapTarget - 6,
                        ),
                        child: SlideHandle(isAdding: isAdding),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
