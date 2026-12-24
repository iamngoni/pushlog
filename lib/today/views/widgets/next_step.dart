//
//  pushlog
//  next_step.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';

/// The one line that says what to do now, and a fact to go with it.
class NextStep extends StatelessWidget {
  const NextStep({required this.lead, this.fact, super.key});

  final String lead;
  final String? fact;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 50),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Text(lead, style: AppType.lead(theme.ink)),
            ),
          ),
          if (fact != null) ...[
            const SizedBox(width: 12),
            Text(fact!, style: AppType.meta(theme.ink2)),
          ],
        ],
      ),
    );
  }
}
