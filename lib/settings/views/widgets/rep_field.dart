//
//  pushlog
//  rep_field.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/settings/models/rep_field_layout.dart';
import 'package:pushlog/settings/views/widgets/rep_field_painter.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// Everything someone has ever done, one mark at a time.
class RepField extends StatelessWidget {
  const RepField({required this.total, required this.latest, super.key});

  final int total;

  /// The newest reps, up to [most] of them, oldest of those first.
  final List<RepMark> latest;

  /// More than ever fit, on the widest screen.
  static const int most = 32000;

  static const double side = 16;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    return Semantics(
      container: true,
      label: l10n.youRepsSpoken(formatCount(total)),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(side, 8, side, 13),
        decoration: BoxDecoration(
          color: theme.lime,
          borderRadius: BorderRadius.circular(AppRadius.block),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final layout = RepFieldLayout.of(
              reps: latest.length,
              width: constraints.maxWidth,
            );
            final words = layout.shown < total
                ? l10n.youRepsLatest(formatCount(layout.shown))
                : l10n.youReps(total);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 14,
                  children: [
                    Text(
                      formatCount(total),
                      textScaler: TextScaler.noScaling,
                      style: AppType.number(46, color: theme.onLime),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        words,
                        style: AppType.meta(
                          theme.onLime,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                if (layout.rows > 0) ...[
                  const SizedBox(height: 5),
                  RepaintBoundary(
                    child: CustomPaint(
                      size: Size(constraints.maxWidth, layout.height),
                      painter: RepFieldPainter(
                        reps: layout.shown == latest.length
                            ? latest
                            : latest.sublist(latest.length - layout.shown),
                        layout: layout,
                        color: theme.onLime,
                        byHandColor: theme.hand,
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
