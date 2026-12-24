//
//  pushlog
//  pushlog_page.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/configs/app_theme.dart';

/// A whole screen: its colour, a readable clock and battery, and a column
/// that does not stretch across a tablet.
class PushlogPage extends StatelessWidget {
  const PushlogPage({
    required this.child,
    this.bottom,
    this.isFullBleed = false,
    this.resizeForKeyboard = true,
    this.fade = AppMotion.deliberate,
    super.key,
  });

  final Widget child;

  /// Stays put under the content, such as the tab bar.
  final Widget? bottom;

  /// Lets the content run behind the clock and past the column.
  final bool isFullBleed;

  final bool resizeForKeyboard;

  /// How long the page takes to change colour. The default is slow enough
  /// to see it turn lime as the last rep goes in.
  final Duration fade;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: theme.overlayStyle,
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: theme.background),
        duration: AppMotion.duration(context, fade),
        curve: AppMotion.settle,
        builder: (context, colour, body) => Scaffold(
          backgroundColor: colour,
          resizeToAvoidBottomInset: resizeForKeyboard,
          body: body,
          bottomNavigationBar: bottom,
        ),
        child: isFullBleed
            ? child
            : SafeArea(
                bottom: bottom == null,
                minimum: const EdgeInsets.only(top: AppLayout.leastTop),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppLayout.maxWidth,
                    ),
                    child: child,
                  ),
                ),
              ),
      ),
    );
  }
}
