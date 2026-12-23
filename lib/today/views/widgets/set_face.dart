//
//  pushlog
//  set_face.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/rep_marks.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// A set in one colour or the other: lime for reps done, grey for reps to
/// come.
class SetFace extends StatelessWidget {
  const SetFace({
    required this.title,
    required this.fact,
    required this.marks,
    required this.isFilled,
    this.hint,
    super.key,
  });

  final String title;
  final String fact;
  final String? hint;
  final List<RepMark> marks;
  final bool isFilled;

  static const double marksTop = 36;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final quiet = isFilled ? theme.onLime2 : theme.ink2;
    return ColoredBox(
      color: isFilled ? theme.lime : theme.slot,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            children: [
              Positioned(
                top: 10,
                left: 0,
                right: 0,
                child: Row(
                  children: [
                    Text(
                      title,
                      style: AppType.note(
                        isFilled ? theme.onLime : theme.ink,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        hint ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.note(quiet),
                      ),
                    ),
                    Text(fact, style: AppType.note(quiet)),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: RepMarks.single(
                  reps: marks,
                  height: constraints.maxHeight - marksTop,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
