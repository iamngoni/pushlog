//
//  pushlog
//  square_button.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/views/widgets/press_feedback.dart';

/// Back, close, one more, one fewer. For the few signs everyone reads
/// without a word beside them.
class SquareButton extends StatelessWidget {
  const SquareButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.width = AppLayout.minTapTarget,
    this.height = AppLayout.minTapTarget,
    this.radius = AppRadius.smallButton,
    this.iconSize = 20,
    this.fill,
    this.ink,
    this.haptic,
    super.key,
  });

  final IconData icon;

  /// Read out by a screen reader. Never drawn.
  final String label;

  final VoidCallback? onPressed;
  final double width;
  final double height;
  final double radius;
  final double iconSize;
  final Color? fill;
  final Color? ink;
  final VoidCallback? haptic;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final box = Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill ?? theme.slot,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(icon, size: iconSize, color: ink ?? theme.ink),
    );
    final feedback = haptic;
    return feedback == null
        ? PressFeedback(onTap: onPressed, semanticLabel: label, child: box)
        : PressFeedback(
            onTap: onPressed,
            semanticLabel: label,
            haptic: feedback,
            child: box,
          );
  }
}
