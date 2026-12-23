//
//  pushlog
//  draw.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test/support/demo_app.dart';
import '../../test/support/demo_photos.dart';
import '../../test/support/demo_services.dart';
import '../../test/support/fonts.dart';
import '../../test/support/pages.dart';

const String out = String.fromEnvironment(
  'OUT',
  defaultValue: 'build/screens',
);
const String photos = String.fromEnvironment('PHOTOS');
const String only = String.fromEnvironment('ONLY');
const int scale = int.fromEnvironment('SCALE', defaultValue: 2);
const int width = int.fromEnvironment('WIDTH', defaultValue: 402);
const int height = int.fromEnvironment('HEIGHT', defaultValue: 874);
const int top = int.fromEnvironment('TOP', defaultValue: 62);
const int bottom = int.fromEnvironment('BOTTOM', defaultValue: 34);
const String platform = String.fromEnvironment(
  'PLATFORM',
  defaultValue: 'ios',
);
const int textPercent = int.fromEnvironment('TEXT', defaultValue: 100);

/// Draws the pages into `OUT/light` or `OUT/dark`.
void drawPages({required bool isDark}) {
  final folder = '$out/${isDark ? 'dark' : 'light'}';

  setUpAll(() async {
    await loadFonts();
    await prepareServices();
    Directory(folder).createSync(recursive: true);
  });

  final wanted = only.isEmpty ? const <String>{} : only.split(',').toSet();
  for (final screen in pages) {
    if (wanted.isNotEmpty && !wanted.contains(screen.name)) continue;
    testWidgets(screen.name, (tester) async {
      debugDefaultTargetPlatformOverride = platform == 'android'
          ? TargetPlatform.android
          : TargetPlatform.iOS;
      final ratio = scale.toDouble();
      tester.view
        ..devicePixelRatio = ratio
        ..physicalSize = Size(width * ratio, height * ratio)
        ..padding = FakeViewPadding(top: top * ratio, bottom: bottom * ratio)
        ..viewPadding = FakeViewPadding(
          top: top * ratio,
          bottom: bottom * ratio,
        );
      addTearDown(tester.view.reset);

      await HttpOverrides.runZoned(
        () async {
          final key = GlobalKey();
          await tester.pumpWidget(
            DemoApp(screen).widget(
              key: key,
              isDark: isDark,
              textPercent: textPercent,
            ),
          );
          await tester.runAsync(() async {
            final context = tester.element(find.byType(MaterialApp));
            for (final asset in const [
              'assets/brand/Pushlog-logo.png',
              'assets/photos/welcome.webp',
            ]) {
              await precacheImage(AssetImage(asset), context);
            }
          });
          await settle(tester);
          await screen.then?.call(tester);
          await settle(tester);

          await tester.runAsync(() async {
            final boundary =
                key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final image = await boundary.toImage(pixelRatio: ratio);
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            File('$folder/${screen.name}.png').writeAsBytesSync(
              bytes!.buffer.asUint8List(),
            );
            image.dispose();
          });
          // Timers that wait for midnight must not outlive the test.
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 5));
        },
        createHttpClient: DemoPhotos(
          photos.isEmpty ? null : photos,
        ).createHttpClient,
      );
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
