//
//  pushlog
//  count_figure.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';
import 'package:pushlog/live/views/widgets/circle_clipper.dart';

/// The count, large enough to read from arm's length, with a disc as large
/// as your face is close.
///
/// Where the two overlap the number turns dark, so neither ever hides the
/// other.
class CountFigure extends StatelessWidget {
  const CountFigure({
    required this.reps,
    required this.color,
    required this.behind,
    required this.disc,
    super.key,
  });

  final int reps;
  final Color color;

  /// The page, seen through the number where the disc crosses it.
  final Color behind;

  /// Width of the disc. Null draws none.
  final double? disc;

  static const double size = 590;

  Widget numberIn(Color color) => Center(
    child: FittedBox(
      child: BigNumber('$reps', size: size, spacing: -8, color: color),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final diameter = disc;
    return Semantics(
      container: true,
      liveRegion: true,
      label: '$reps',
      excludeSemantics: true,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          numberIn(color),
          if (diameter != null)
            TweenAnimationBuilder<double>(
              tween: Tween(end: diameter),
              // Longer than one camera frame and shorter than two, so the
              // disc glides instead of stepping.
              duration: AppMotion.duration(
                context,
                const Duration(milliseconds: 90),
              ),
              builder: (context, shown, child) => ClipOval(
                clipper: CircleClipper(shown),
                child: child,
              ),
              child: ColoredBox(color: color, child: numberIn(behind)),
            ),
        ],
      ),
    );
  }
}
