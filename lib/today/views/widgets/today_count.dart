//
//  pushlog
//  today_count.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';
import 'package:pushlog/l10n/l10n.dart';

/// Reps done over reps asked for, as wide as the page.
class TodayCount extends StatelessWidget {
  const TodayCount({
    required this.reps,
    required this.target,
    this.isInstant = false,
    super.key,
  });

  final int reps;
  final int target;

  /// Keeps up with a finger instead of counting its way there.
  final bool isInstant;

  static const double size = 179;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    return Semantics(
      container: true,
      label: context.l10n.countSpoken(reps, target),
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<int>(
              tween: IntTween(end: reps),
              duration: isInstant
                  ? Duration.zero
                  : AppMotion.duration(context, AppMotion.deliberate),
              curve: AppMotion.settle,
              builder: (context, shown, _) => BigNumber(
                '$shown',
                size: size,
                spacing: -4.4,
                color: theme.ink,
              ),
            ),
            BigNumber(
              '/$target',
              size: size,
              spacing: -4.4,
              color: theme.slotMark,
            ),
          ],
        ),
      ),
    );
  }
}
