//
//  pushlog
//  clock_figure.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_type.dart';

/// A time of day set large, with "AM" or "PM" small beside it.
class ClockFigure extends StatelessWidget {
  const ClockFigure(
    this.time, {
    required this.size,
    required this.color,
    super.key,
  });

  /// Written the way the phone writes it, "7:00 AM" or "07:00".
  final String time;
  final double size;
  final Color color;

  static final RegExp space = RegExp(r'\s+');

  @override
  Widget build(BuildContext context) {
    final parts = time.split(space);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: parts.first),
          for (final part in parts.skip(1))
            TextSpan(
              text: ' $part',
              style: TextStyle(fontSize: size * 0.4),
            ),
        ],
      ),
      maxLines: 1,
      textScaler: TextScaler.noScaling,
      style: AppType.number(size, color: color, height: 1),
    );
  }
}
