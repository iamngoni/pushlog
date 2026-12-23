//
//  pushlog
//  device.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';

/// What a store picture is of, and how large each store wants it.
enum Device {
  iphone(
    canvas: Size(440, 956),
    ratio: 3,
    page: Size(402, 874),
    inset: EdgeInsets.only(top: 62, bottom: 34),
    frame: 344,
    bezel: 7,
    corner: 52,
    margin: 34,
    top: 46,
    title: 52,
    detail: 19,
  ),
  ipad(
    canvas: Size(1032, 1376),
    ratio: 2,
    page: Size(1032, 1376),
    inset: EdgeInsets.only(top: 32, bottom: 25),
    frame: 812,
    bezel: 17,
    corner: 40,
    margin: 110,
    top: 74,
    title: 68,
    detail: 29,
    isWide: true,
    name: 'iPad',
  ),
  android(
    canvas: Size(360, 640),
    ratio: 3,
    page: Size(412, 846),
    inset: EdgeInsets.only(top: 40, bottom: 24),
    frame: 256,
    bezel: 5,
    corner: 30,
    margin: 26,
    top: 22,
    title: 37,
  );

  const Device({
    required this.canvas,
    required this.ratio,
    required this.page,
    required this.inset,
    required this.frame,
    required this.bezel,
    required this.corner,
    required this.margin,
    required this.top,
    required this.title,
    this.detail,
    this.isWide = false,
    this.name = 'phone',
  });

  /// The whole picture, in points.
  final Size canvas;

  /// Pixels to a point.
  final double ratio;

  /// The screen the app thinks it is on, and what covers its edges.
  final Size page;
  final EdgeInsets inset;

  /// How wide the device is drawn, its edge included.
  final double frame;
  final double bezel;
  final double corner;

  /// Where the words start, and how large they are. Google's pictures are
  /// too short for a second line.
  final double margin;
  final double top;
  final double title;
  final double? detail;

  /// Whether the title fits on one line.
  final bool isWide;

  /// What the words around it call it.
  final String name;

  String wordsFor(String words) => words.replaceAll('phone', name);

  double get pageScale => (frame - bezel * 2) / page.width;
  double get frameHeight => page.height * pageScale + bezel * 2;
}
