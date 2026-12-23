//
//  pushlog
//  pushlog_sheet.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/material.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';

/// The one shape every sheet in the app has: a rounded top, a grabber, and
/// the page dimmed behind it.
class PushlogSheet extends StatelessWidget {
  const PushlogSheet({required this.child, super.key});

  final Widget child;

  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
  }) {
    // A sheet over the lime page is still an ordinary sheet.
    final theme = AppTheme.ofPhone(context);
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      elevation: 0,
      barrierColor: AppTheme.scrim,
      backgroundColor: theme.background,
      constraints: const BoxConstraints(maxWidth: AppLayout.maxWidth),
      shape: RoundedRectangleBorder(
        // Dimming a dark page is not enough to show where a sheet starts.
        side: theme.isDark ? BorderSide(color: theme.line) : BorderSide.none,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      builder: (context) => PushlogSheet(child: builder(context)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 26,
              child: Center(
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: theme.slotMark,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
            Flexible(child: child),
            // On top of the space each sheet leaves under its own buttons.
            SizedBox(
              height: AppLayout.bottomInset(context, least: 4, into: 13),
            ),
          ],
        ),
      ),
    );
  }
}
