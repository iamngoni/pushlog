//
//  pushlog
//  effort_picker.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_haptics.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/live/views/widgets/effort_painter.dart';

/// How hard a set was, on ten steps that get taller.
class EffortPicker extends StatelessWidget {
  const EffortPicker({
    required this.effort,
    required this.onChanged,
    super.key,
  });

  /// 1 to 10, or null until it has been rated.
  final int? effort;
  final ValueChanged<int> onChanged;

  static String wordFor(int effort, AppLocalizations l10n) => switch (effort) {
    <= 3 => l10n.effortLight,
    <= 6 => l10n.effortModerate,
    <= 8 => l10n.effortHard,
    _ => l10n.effortAllOut,
  };

  static String valueFor(int effort, AppLocalizations l10n) =>
      l10n.effortValue(effort, wordFor(effort, l10n));

  void choose(int next) {
    if (next == effort) return;
    AppHaptics.tick();
    onChanged(next);
  }

  void chooseAt(double x, double width) =>
      choose((x / width * 10).floor().clamp(0, 9) + 1);

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final chosen = effort;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(l10n.effortTitle, style: AppType.action(theme.ink)),
            ),
            const SizedBox(width: 12),
            ExcludeSemantics(
              child: Text(
                chosen == null ? l10n.effortUnset : valueFor(chosen, l10n),
                style: chosen == null
                    ? AppType.meta(theme.ink2)
                    : AppType.action(theme.ink),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return Semantics(
              container: true,
              slider: true,
              label: l10n.effortTitle,
              value: chosen == null ? l10n.effortUnset : valueFor(chosen, l10n),
              increasedValue: valueFor(math.min((chosen ?? 0) + 1, 10), l10n),
              decreasedValue: valueFor(math.max((chosen ?? 2) - 1, 1), l10n),
              onIncrease: (chosen ?? 0) < 10
                  ? () => choose((chosen ?? 0) + 1)
                  : null,
              onDecrease: (chosen ?? 0) > 1 ? () => choose(chosen! - 1) : null,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapDown: (details) =>
                    chooseAt(details.localPosition.dx, width),
                onHorizontalDragUpdate: (details) =>
                    chooseAt(details.localPosition.dx, width),
                child: CustomPaint(
                  size: Size(width, 66),
                  painter: EffortPainter(
                    effort: chosen ?? 0,
                    color: theme.ink,
                    emptyColor: theme.slot,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 11),
        ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(valueFor(1, l10n), style: AppType.note(theme.ink2)),
              Text(valueFor(10, l10n), style: AppType.note(theme.ink2)),
            ],
          ),
        ),
      ],
    );
  }
}
