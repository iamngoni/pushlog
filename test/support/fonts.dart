//
//  pushlog
//  fonts.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/services.dart';

/// Tests draw every letter as a square unless the real fonts are loaded, and
/// squares are wider than words.
Future<void> loadFonts() async {
  for (final (family, files) in const [
    ('Barlow', ['Barlow-Medium', 'Barlow-SemiBold', 'Barlow-Bold']),
    ('BarlowCondensed', ['BarlowCondensed-SemiBold']),
    ('PushlogIcons', ['PushlogIcons']),
    ('PushlogIconsBold', ['PushlogIconsBold']),
    ('PushlogIconsFill', ['PushlogIconsFill']),
  ]) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(rootBundle.load('assets/fonts/$file.ttf'));
    }
    await loader.load();
  }
}
