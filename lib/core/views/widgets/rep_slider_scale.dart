//
//  pushlog
//  rep_slider_scale.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/rep_marks_geometry.dart';

/// The numbers along a slider.
class RepSliderScale extends StatelessWidget {
  const RepSliderScale({
    required this.marks,
    required this.length,
    required this.every,
    required this.side,
    required this.color,
    super.key,
  });

  final RepMarksGeometry marks;

  /// Reps from one end to the other.
  final int length;

  /// Reps from one number to the next.
  final int every;

  /// Space before the first mark.
  final double side;
  final Color color;

  static const double labelWidth = 40;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var number = every; number < length; number += every)
          Positioned(
            top: 13,
            left:
                side +
                marks.xOf(number - 1) +
                marks.markWidth / 2 -
                labelWidth / 2,
            width: labelWidth,
            child: Text(
              '$number',
              textAlign: TextAlign.center,
              textScaler: TextScaler.noScaling,
              style: AppType.text(14.5, color: color),
            ),
          ),
      ],
    );
  }
}
