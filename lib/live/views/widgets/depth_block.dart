//
//  pushlog
//  depth_block.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/rep_marks.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// One set, large enough to see each rep get shallower.
class DepthBlock extends StatelessWidget {
  const DepthBlock({
    required this.marks,
    required this.left,
    this.right,
    super.key,
  });

  final List<RepMark> marks;
  final String left;
  final String? right;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.block),
      child: ColoredBox(
        color: theme.lime,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      left,
                      style: AppType.note(
                        theme.onLime,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (right != null)
                    Text(right!, style: AppType.note(theme.onLime2)),
                ],
              ),
              const SizedBox(height: 10),
              RepMarks.single(reps: marks, height: 82),
            ],
          ),
        ),
      ),
    );
  }
}
