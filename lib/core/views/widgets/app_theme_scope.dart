//
//  pushlog
//  app_theme_scope.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';

/// Gives everything below it one fixed palette.
///
/// Light and dark follow the phone, but a finished day is lime and the
/// counting screen is dark whichever the phone is set to. Wrapping those
/// pages in a scope means every row, button and mark inside picks up the
/// right colours without being told which page it is on.
class AppThemeScope extends InheritedWidget {
  const AppThemeScope({required this.theme, required super.child, super.key});

  final AppTheme theme;

  static AppTheme? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppThemeScope>()?.theme;

  @override
  bool updateShouldNotify(AppThemeScope oldWidget) => theme != oldWidget.theme;
}
