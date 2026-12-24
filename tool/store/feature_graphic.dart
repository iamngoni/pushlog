//
//  pushlog
//  feature_graphic.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/pushlog_logo.dart';
import 'package:pushlog/core/views/widgets/rep_marks.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// The banner Google Play puts above a listing.
class FeatureGraphic extends StatelessWidget {
  const FeatureGraphic({super.key});

  static const Size size = Size(1024, 500);

  /// Two sets, the second one tiring.
  static const List<List<int>> depths = [
    [70, 78, 84, 90, 94, 97, 98, 97, 96, 94, 93, 91, 90, 88],
    [96, 98, 97, 95, 92, 90, 87, 84, 81, 77, 73, 68],
  ];

  @override
  Widget build(BuildContext context) {
    const theme = AppTheme.finished;
    return ColoredBox(
      color: theme.background,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(64, 54, 64, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                PushlogLogo(height: 40, color: theme.ink),
                const SizedBox(width: 14),
                Text(
                  'Pushlog',
                  style: AppType.text(
                    34,
                    color: theme.ink,
                    weight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Every push-up leaves a mark',
              style: AppType.number(84, color: theme.ink, height: 1),
            ),
            const Spacer(),
            RepMarks(
              sets: [
                for (final set in depths)
                  [
                    for (final depth in set)
                      RepMark.measured(
                        depth: depth,
                        time: const Duration(seconds: 2),
                      ),
                  ],
              ],
              height: 238,
              setGap: 34,
              color: theme.ink,
            ),
          ],
        ),
      ),
    );
  }
}
