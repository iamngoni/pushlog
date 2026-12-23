//
//  pushlog
//  rep_callout.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/history/views/widgets/callout_layout.dart';

/// Says what the mark under it is, and points at it.
class RepCallout extends StatelessWidget {
  const RepCallout({
    required this.words,
    required this.x,
    required this.markHeight,
    super.key,
  });

  final String words;

  /// Middle of the mark, from the left of this widget.
  final double x;

  /// How tall the mark stands, so the line stops just above it.
  final double markHeight;

  /// Between the bubble and the tallest mark there could be.
  static const double gap = 14;

  static double heightIn(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(16) * 1.25 + 18;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final height = heightIn(context);
    return ExcludeSemantics(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: x - 1,
            top: height,
            bottom: markHeight + 4,
            width: 2,
            child: ColoredBox(color: theme.blue),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: height,
            child: CustomSingleChildLayout(
              delegate: CalloutLayout(x: x),
              child: Container(
                height: height,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: theme.blue,
                  borderRadius: BorderRadius.circular(AppRadius.lane),
                ),
                alignment: Alignment.center,
                child: Text(
                  words,
                  maxLines: 1,
                  softWrap: false,
                  style: AppType.text(
                    16,
                    color: theme.onAct,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
