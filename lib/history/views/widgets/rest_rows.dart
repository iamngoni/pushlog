//
//  pushlog
//  rest_rows.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/l10n/l10n.dart';

/// Days without reps: a short dash each, so a gap looks like a gap without
/// being told off for it. A long one is counted instead.
class RestRows extends StatelessWidget {
  const RestRows({required this.days, super.key});

  final List<DateTime> days;

  static const int mostDashes = 6;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    if (days.length > mostDashes) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          l10n.historyRestDays(days.length),
          style: AppType.note(theme.ink3),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final day in days)
          Semantics(
            label: l10n.historyRestSpoken(formatDay(day)),
            child: SizedBox(
              height: 10,
              child: Center(
                widthFactor: 1,
                child: Container(
                  width: 14,
                  height: 3,
                  decoration: BoxDecoration(
                    color: theme.slotMark,
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
