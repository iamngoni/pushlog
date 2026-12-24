//
//  pushlog
//  tablet_zoom.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:ui' show DisplayFeature;

import 'package:flutter/widgets.dart';

/// Draws the whole app larger on a tablet.
///
/// The pages are made for something you read from the floor. Left at the
/// size they have on a phone they get lost in the middle of a tablet, and
/// stretched to its edges a set of push-ups is a foot wide. So a tablet
/// shows the same page, larger.
class TabletZoom extends StatelessWidget {
  const TabletZoom({required this.child, super.key});

  final Widget child;

  /// A screen has to be wider than this, both ways round, before anything
  /// grows. No phone is.
  static const double narrowest = 600;

  /// Larger than this and a page no longer fits the height of a tablet.
  static const double most = 1.5;

  static double zoomFor(Size size) =>
      (size.shortestSide / narrowest).clamp(1, most).toDouble();

  /// What the app is told about the screen, so that it lays itself out for
  /// the smaller one it is drawn on before it grows.
  static MediaQueryData zoomed(MediaQueryData media) {
    final zoom = zoomFor(media.size);
    return media.copyWith(
      size: media.size / zoom,
      devicePixelRatio: media.devicePixelRatio * zoom,
      padding: media.padding / zoom,
      viewPadding: media.viewPadding / zoom,
      viewInsets: media.viewInsets / zoom,
      systemGestureInsets: media.systemGestureInsets / zoom,
      displayFeatures: [
        for (final feature in media.displayFeatures)
          DisplayFeature(
            bounds: Rect.fromLTRB(
              feature.bounds.left / zoom,
              feature.bounds.top / zoom,
              feature.bounds.right / zoom,
              feature.bounds.bottom / zoom,
            ),
            type: feature.type,
            state: feature.state,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = zoomed(MediaQuery.of(context));
    // The same widgets whatever the size, so that a window someone is
    // resizing keeps the page they were on.
    return FittedBox(
      fit: BoxFit.fill,
      child: SizedBox.fromSize(
        size: media.size,
        child: MediaQuery(data: media, child: child),
      ),
    );
  }
}
