//
//  pushlog
//  ids.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math';

/// A random 32-character id for something made on this phone.
String newId() {
  final random = Random.secure();
  return [
    for (var byte = 0; byte < 16; byte++)
      random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}
