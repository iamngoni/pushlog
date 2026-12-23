//
//  pushlog
//  app_type.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';

/// Two typefaces, each with one job.
///
/// **Barlow Condensed** is for numbers and the largest titles. It is narrow,
/// so "132/150" still fits the width of a phone at a size you can read from
/// the floor. **Barlow** is for everything you read as a sentence.
abstract final class AppType {
  static const String family = 'Barlow';
  static const String numberFamily = 'BarlowCondensed';

  /// Digits and capitals stand 0.7 of the font size tall, in both faces.
  static const double digitHeight = 0.7;

  /// Numbers and page titles.
  static TextStyle number(
    double size, {
    required Color color,
    double height = 1.1,
    double spacing = 0,
    bool aligned = false,
  }) => TextStyle(
    fontFamily: numberFamily,
    fontSize: size,
    fontWeight: FontWeight.w600,
    height: height,
    letterSpacing: spacing,
    // Only where numbers sit in a column or tick in place. Everywhere else
    // the natural widths look better, a "1" most of all.
    fontFeatures: aligned ? const [FontFeature.tabularFigures()] : null,
    color: color,
  );

  static TextStyle text(
    double size, {
    required Color color,
    FontWeight weight = FontWeight.w500,
    double height = 1.25,
  }) => TextStyle(
    fontFamily: family,
    fontSize: size,
    fontWeight: weight,
    height: height,
    // Material spaces letters out unless it is told not to.
    letterSpacing: 0,
    color: color,
  );

  /// Under a tab icon.
  static TextStyle tab(Color color, {required bool selected}) => text(
    12.5,
    color: color,
    weight: selected ? FontWeight.w700 : FontWeight.w500,
  );

  /// Along the axis of a chart.
  static TextStyle axis(Color color) => text(13, color: color);

  /// The smallest sentence in the app.
  static TextStyle note(Color color, {FontWeight? weight}) =>
      text(15, color: color, weight: weight ?? FontWeight.w500, height: 1.3);

  /// The second line of a row.
  static TextStyle detail(Color color) => text(15.5, color: color);

  /// Facts set beside a heading.
  static TextStyle meta(Color color, {FontWeight? weight}) =>
      text(16.5, color: color, weight: weight ?? FontWeight.w500);

  /// Sentences.
  static TextStyle body(Color color) => text(17, color: color, height: 1.35);

  /// The first line of a row.
  static TextStyle row(Color color, {FontWeight? weight}) =>
      text(17.5, color: color, weight: weight ?? FontWeight.w500);

  /// The value at the end of a row.
  static TextStyle value(Color color) =>
      text(17, color: color, weight: FontWeight.w600);

  /// Names a group of rows, or the page in its header.
  static TextStyle section(Color color) =>
      text(18, color: color, weight: FontWeight.w600);

  /// Buttons, and the heading that says how a race stands.
  static TextStyle action(Color color) =>
      text(19, color: color, weight: FontWeight.w600);

  /// The one line that says what to do next.
  static TextStyle lead(Color color) =>
      text(22, color: color, weight: FontWeight.w600);
}
