//
//  pushlog
//  slide_handle.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/configs/app_theme.dart';

/// The grip at the end of the reps you have done. It grows once it is held.
class SlideHandle extends StatelessWidget {
  const SlideHandle({required this.isAdding, super.key});

  final bool isAdding;

  static Size sizeOf(int adding) =>
      adding > 0 ? const Size(38, 46) : const Size(34, 38);

  static double widthOf(int adding) => sizeOf(adding).width;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final size = sizeOf(isAdding ? 1 : 0);
    return AnimatedContainer(
      duration: AppMotion.duration(context, AppMotion.fast),
      curve: AppMotion.settle,
      width: size.width,
      height: size.height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: theme.act,
        borderRadius: BorderRadius.horizontal(
          right: Radius.circular(isAdding ? 14 : 12),
        ),
      ),
      child: Icon(AppIcons.right, size: 15, color: theme.onAct),
    );
  }
}
