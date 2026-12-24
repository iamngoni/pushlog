//
//  pushlog
//  hold_ring.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/live/views/widgets/hold_ring_painter.dart';

/// Closes while someone holds still, and starts the count when it is whole.
class HoldRing extends StatelessWidget {
  const HoldRing({required this.progress, this.size = 240, super.key});

  /// 0 to 1.
  final double progress;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.positionHoldTitle,
      value: context.l10n.positionHoldSpoken((progress * 100).round()),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: progress),
        duration: AppMotion.duration(context, AppMotion.instant),
        builder: (context, shown, _) => CustomPaint(
          size: Size.square(size),
          painter: HoldRingPainter(progress: shown),
        ),
      ),
    );
  }
}
