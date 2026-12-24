//
//  pushlog
//  light_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

// Draws every page of the app with made-up people, straight to PNG. The
// light and dark sets run side by side:
//
//   flutter test tool/screens \
//     --dart-define=OUT=/tmp/screens --dart-define=PHOTOS=/path/to/portraits
//
// ONLY=today,history draws just those. SCALE, WIDTH, HEIGHT, TOP and BOTTOM
// describe the phone, PLATFORM is ios or android, and TEXT is the size of
// the text in percent.
import 'draw.dart';

void main() => drawPages(isDark: false);
