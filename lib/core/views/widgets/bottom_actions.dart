//
//  pushlog
//  bottom_actions.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';

/// Keeps a page's main button under the thumb while the page scrolls.
class BottomActions extends StatelessWidget {
  const BottomActions({required this.child, super.key});

  final Widget child;

  /// How far up the page the content fades out. A row cut in half by a hard
  /// edge looks like a mistake, a faded one looks like there is more.
  static const double fade = 22;

  @override
  Widget build(BuildContext context) {
    final page = AppTheme.of(context).background;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: -fade,
          height: fade,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [page.withValues(alpha: 0), page],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          top: false,
          bottom: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppLayout.maxWidth),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppLayout.side,
                  8,
                  AppLayout.side,
                  AppLayout.bottomInset(context),
                ),
                child: child,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
