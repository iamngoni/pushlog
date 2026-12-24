//
//  pushlog
//  store_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

// Draws the pictures both stores show, from the app's own pages with
// made-up people in them:
//
//   flutter test tool/store
//
// They go to store/ios/screenshots and store/android. ONLY=1-today,3-review
// draws just those, and OUT=/tmp/store puts them somewhere else.
//
// Pictures of the watch come from a watch. See store/README.md.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test/support/demo_app.dart';
import '../../test/support/demo_photos.dart';
import '../../test/support/demo_services.dart';
import '../../test/support/fonts.dart';
import '../../test/support/pages.dart';
import 'device.dart';
import 'feature_graphic.dart';
import 'opaque_png.dart';
import 'picture_canvas.dart';
import 'pictures.dart';

const String out = String.fromEnvironment('OUT', defaultValue: 'store');
const String only = String.fromEnvironment('ONLY');

const Map<Device, String> folders = {
  Device.iphone: 'ios/screenshots/iphone',
  Device.ipad: 'ios/screenshots/ipad',
  Device.android: 'android/screenshots/phone',
};

/// The clock belongs to the phone, so it is in the phone's own typeface.
Future<void> loadPhoneFonts() async {
  final flutter = Platform.environment['FLUTTER_ROOT'];
  for (final (family, path) in [
    ('SF', '/System/Library/Fonts/SFNS.ttf'),
    (
      'Roboto',
      '$flutter/bin/cache/artifacts/material_fonts/Roboto-Medium.ttf',
    ),
  ]) {
    final bytes = File(path).readAsBytesSync();
    final loader = FontLoader(family)
      ..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  }
}

Future<void> save(
  WidgetTester tester,
  GlobalKey key, {
  required double ratio,
  required String path,
}) => tester.runAsync(() async {
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: ratio);
  final pixels = await image.toByteData();
  final bytes = opaquePng(pixels!, width: image.width, height: image.height);
  image.dispose();
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes);
});

Future<void> loadPictures(WidgetTester tester, Finder within) =>
    tester.runAsync(() async {
      final context = tester.element(within);
      await precacheImage(
        const AssetImage('assets/photos/welcome.webp'),
        context,
      );
    });

void main() {
  setUpAll(() async {
    await loadFonts();
    await loadPhoneFonts();
    await prepareServices();
  });

  final wanted = only.isEmpty ? const <String>{} : only.split(',').toSet();

  for (final MapEntry(key: device, value: folder) in folders.entries) {
    for (final picture in pictures) {
      if (wanted.isNotEmpty && !wanted.contains(picture.name)) continue;
      testWidgets('$folder/${picture.name}', (tester) async {
        debugDefaultTargetPlatformOverride = device == Device.android
            ? TargetPlatform.android
            : TargetPlatform.iOS;
        tester.view
          ..devicePixelRatio = device.ratio
          ..physicalSize = device.canvas * device.ratio;
        addTearDown(tester.view.reset);
        // Google puts a label on pictures with generated faces in them.
        final photos = DemoPhotos(
          device == Device.android ? null : 'tool/store/portraits',
        );
        debugNetworkImageHttpClientProvider = () =>
            photos.createHttpClient(null);
        imageCache
          ..clear()
          ..clearLiveImages();
        final screen = pages.firstWhere((page) => page.name == picture.page);
        final app = DemoApp(screen);
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: PictureCanvas(
                picture: picture,
                device: device,
                child: app.widget(),
              ),
            ),
          ),
        );
        await loadPictures(tester, find.byType(MaterialApp));
        await settle(tester);
        await screen.then?.call(tester);
        await settle(tester);
        await save(
          tester,
          key,
          ratio: device.ratio,
          path: '$out/$folder/${picture.name}.png',
        );
        // Timers that wait for midnight must not outlive the test.
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
        await app.close();
        debugNetworkImageHttpClientProvider = null;
        debugDefaultTargetPlatformOverride = null;
      });
    }
  }

  if (wanted.isEmpty || wanted.contains('feature')) {
    testWidgets('feature graphic', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = FeatureGraphic.size;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: FeatureGraphic(),
          ),
        ),
      );
      await loadPictures(tester, find.byType(FeatureGraphic));
      await tester.pumpAndSettle();
      await save(
        tester,
        key,
        ratio: 1,
        path: '$out/android/graphics/feature-graphic-1024x500.png',
      );
    });
  }
}
