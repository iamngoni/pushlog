//
//  pushlog
//  stat_row.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';

/// Up to four figures side by side, each with a word for what it is.
///
/// Leave out whatever is not known. An empty column says less than a gap
/// and takes up the same room.
class StatRow extends StatelessWidget {
  const StatRow({required this.stats, super.key});

  final List<({String value, String label})> stats;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final stat in stats)
            SizedBox(
              // Always in quarters, so two stats line up with four.
              width: constraints.maxWidth / 4,
              child: MergeSemantics(
                child: Padding(
                  padding: EdgeInsets.only(right: stat == stats.last ? 0 : 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: BigNumber(
                          stat.value,
                          size: 31,
                          color: theme.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          stat.label,
                          maxLines: 1,
                          style: AppType.note(theme.ink2),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
