//
//  pushlog
//  tablet_zoom_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' as widgets;
import 'package:glados/glados.dart';
import 'package:pushlog/app/views/widgets/tablet_zoom.dart';

import '../../support/demo_app.dart';
import '../../support/demo_services.dart';
import '../../support/fonts.dart';
import '../../support/page_tester.dart';
import '../../support/pages.dart';

extension on Any {
  Generator<Size> get screen => combine2(
    doubleInRange(280, 1600),
    doubleInRange(280, 1600),
    Size.new,
  );
}

void main() {
  Glados(any.screen).test('no phone is drawn any larger', (size) {
    final zoom = TabletZoom.zoomFor(size);
    if (size.shortestSide <= TabletZoom.narrowest) expect(zoom, 1);
    expect(zoom, inInclusiveRange(1, TabletZoom.most));
  });

  Glados(any.screen).test('turning a tablet over changes nothing', (size) {
    expect(TabletZoom.zoomFor(size.flipped), TabletZoom.zoomFor(size));
  });

  Glados2(
    any.screen,
    any.doubleInRange(0, 400),
  ).test('a larger screen never leaves a page less room', (size, more) {
    final larger = Size(size.width + more, size.height + more);
    final room = TabletZoom.zoomed(MediaQueryData(size: size)).size;
    final then = TabletZoom.zoomed(MediaQueryData(size: larger)).size;
    expect(
      then.shortestSide,
      greaterThanOrEqualTo(room.shortestSide - 0.001),
    );
  });

  Glados2(
    any.screen,
    any.doubleInRange(0, 60),
  ).test('the page and what covers its edges grow by as much', (size, edge) {
    final zoom = TabletZoom.zoomFor(size);
    final media = TabletZoom.zoomed(
      MediaQueryData(
        size: size,
        padding: EdgeInsets.all(edge),
        viewInsets: EdgeInsets.only(bottom: edge * 5),
      ),
    );
    expect(media.size.width * zoom, closeTo(size.width, 0.001));
    expect(media.size.height * zoom, closeTo(size.height, 0.001));
    expect(media.padding.top * zoom, closeTo(edge, 0.001));
    expect(media.viewInsets.bottom * zoom, closeTo(edge * 5, 0.001));
  });

  widgets.testWidgets('resizing the window keeps the page someone is on', (
    tester,
  ) async {
    await loadFonts();
    await prepareServices();
    final today = pages.firstWhere((screen) => screen.name == 'today');
    await tester.open(DemoApp(today), size: const Size(420, 900));
    await tester.tapWords('You');
    final name = widgets.find.text('Remind me');
    final before = tester.getRect(name).height;

    tester.view.physicalSize = const Size(1032, 1376);
    await tester.rest();
    expect(tester.getRect(name).height, closeTo(before * 1.5, 0.5));

    // And a finger still lands on what is under it.
    await tester.tapWords('Friends');
    expect(widgets.find.text('12 reps to catch maya'), widgets.findsOneWidget);
  });
}
