//
//  pushlog
//  picture.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';

/// One picture in a listing: a page of the app and what to say about it.
class Picture {
  const Picture(
    this.name, {
    required this.page,
    required this.title,
    required this.detail,
    this.theme = AppTheme.light,
    this.ground,
    this.isPageDark = false,
  });

  /// The file it is saved as. Stores show them in this order.
  final String name;

  /// Which of `pages` in `test/support/pages.dart` it shows.
  final String page;

  final String title;
  final String detail;

  /// The colours of the words around the device.
  final AppTheme theme;

  /// Behind the device, when it is not the theme's own panel.
  final Color? ground;

  /// Whether the clock and the battery are drawn in white.
  final bool isPageDark;
}
