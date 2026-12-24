//
//  pushlog
//  section_heading.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/whole_words.dart';

/// Names the group of rows under it, with one fact beside it if there is
/// one worth knowing.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {this.fact, this.top = 22, super.key});

  final String title;
  final String? fact;
  final double top;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: WholeWords(title, style: AppType.section(theme.ink)),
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
