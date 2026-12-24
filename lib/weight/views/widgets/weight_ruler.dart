//
//  pushlog
//  weight_ruler.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_haptics.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/weight/models/weight_scale.dart';
import 'package:pushlog/weight/views/widgets/ruler_painter.dart';
import 'package:pushlog/weight/views/widgets/ruler_physics.dart';

/// Picks a weight by sliding a tape measure under a needle.
///
/// It starts at the last weigh-in, so most days it is a nudge.
class WeightRuler extends StatefulWidget {
  const WeightRuler({
    required this.tenths,
    required this.scale,
    required this.onChanged,
    this.last,
    super.key,
  });

  final int tenths;
  final WeightScale scale;
  final ValueChanged<int> onChanged;

  /// The weigh-in before this one, marked with a small arrow.
  final int? last;

  static const double height = 90;

  /// Width of a tenth.
  static const double tick = 9;

  @override
  State<WeightRuler> createState() => _WeightRulerState();
}

class _WeightRulerState extends State<WeightRuler> {
  late final ScrollController scroll = ScrollController(
    initialScrollOffset: offsetFor(widget.tenths),
  )..addListener(follow);

  final Stopwatch sinceTick = Stopwatch()..start();

  int get firstWhole => widget.scale.lowest ~/ 10;
  int get lastWhole => widget.scale.highest ~/ 10;

  double offsetFor(int tenths) => (tenths - firstWhole * 10) * WeightRuler.tick;

  void follow() {
    final next = (scroll.offset / WeightRuler.tick).round() + firstWhole * 10;
    final tenths = next.clamp(widget.scale.lowest, widget.scale.highest);
    if (tenths == widget.tenths) return;
    // A fast flick passes hundreds of these.
    if (sinceTick.elapsedMilliseconds > 35) {
      AppHaptics.tick();
      sinceTick.reset();
    }
    widget.onChanged(tenths);
  }

  void nudge(int by) => unawaited(
    scroll.animateTo(
      offsetFor(widget.tenths + by),
      duration: AppMotion.fast,
      curve: AppMotion.settle,
    ),
  );

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final scale = widget.scale;
    final tenths = widget.tenths;
    return Semantics(
      container: true,
      slider: true,
      label: context.l10n.weightToday,
      value: scale.format(tenths),
      increasedValue: scale.format(tenths + 1),
      decreasedValue: scale.format(tenths - 1),
      onIncrease: tenths < scale.highest ? () => nudge(1) : null,
      onDecrease: tenths > scale.lowest ? () => nudge(-1) : null,
      excludeSemantics: true,
      child: SizedBox(
        height: WeightRuler.height,
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            children: [
              ListView.builder(
                controller: scroll,
                scrollDirection: Axis.horizontal,
                physics: const RulerPhysics(step: WeightRuler.tick),
                padding: EdgeInsets.symmetric(
                  horizontal: constraints.maxWidth / 2,
                ),
                itemExtent: WeightRuler.tick * 10,
                itemCount: lastWhole - firstWhole + 1,
                addRepaintBoundaries: false,
                addAutomaticKeepAlives: false,
                addSemanticIndexes: false,
                itemBuilder: (context, index) => CustomPaint(
                  painter: RulerPainter(
                    whole: firstWhole + index,
                    marked: widget.last,
                    tick: WeightRuler.tick,
                    theme: theme,
                  ),
                ),
              ),
              Positioned(
                left: constraints.maxWidth / 2 - 2.5,
                top: 0,
                width: 5,
                height: 76,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.blue,
                      borderRadius: BorderRadius.circular(2.5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
