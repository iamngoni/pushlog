//
//  pushlog
//  app_theme.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/app_theme_scope.dart';

/// Every colour the app paints with.
///
/// Each one has a single job, and keeps it on every screen:
///
/// * **Lime** means reps you have done, and nothing else. A page turns lime
///   when the day is finished. It is never a button, a link or a highlight.
/// * **Blue** is body weight, and the one data point under your finger.
/// * **Red** is heart rate, and anything that deletes.
/// * **Ink** carries the words and the buttons.
///
/// Friends' reps are drawn in [other] because their depth is not shared, so
/// a lime bar is always yours.
@immutable
class AppTheme {
  const AppTheme({
    required this.brightness,
    required this.background,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.line,
    required this.slot,
    required this.slotMark,
    required this.panel,
    required this.lime,
    required this.onLime,
    required this.onLime2,
    required this.limeLine,
    required this.hand,
    required this.other,
    required this.otherMark,
    required this.act,
    required this.onAct,
    required this.blue,
    required this.blueSoft,
    required this.red,
    required this.redSoft,
  });

  static const AppTheme light = AppTheme(
    brightness: Brightness.light,
    background: Color(0xFFFFFFFF),
    ink: Color(0xFF14160E),
    ink2: Color(0xFF55594A),
    ink3: Color(0xFF6B6F60),
    line: Color(0xFFE2E6D8),
    slot: Color(0xFFEEF1E5),
    slotMark: Color(0xFF838972),
    panel: Color(0xFFF5F7EF),
    lime: Color(0xFFC8F135),
    onLime: Color(0xFF14160E),
    onLime2: Color(0xFF465415),
    limeLine: Color(0xFFAFD51F),
    hand: Color(0xFF66830F),
    other: Color(0xFFDDE1D0),
    otherMark: Color(0xFF3C4033),
    act: Color(0xFF14160E),
    onAct: Color(0xFFFFFFFF),
    blue: Color(0xFF2E49EE),
    blueSoft: Color(0xFFE4E9FE),
    red: Color(0xFFC9331C),
    redSoft: Color(0xFFFCE7E2),
  );

  static const AppTheme dark = AppTheme(
    brightness: Brightness.dark,
    background: Color(0xFF11130C),
    ink: Color(0xFFF3F6E8),
    ink2: Color(0xFFB3B8A4),
    ink3: Color(0xFF969B86),
    line: Color(0xFF2B2F22),
    slot: Color(0xFF1F2318),
    slotMark: Color(0xFF6A7059),
    panel: Color(0xFF191C13),
    lime: Color(0xFFC8F135),
    onLime: Color(0xFF14160E),
    onLime2: Color(0xFF465415),
    limeLine: Color(0xFFAFD51F),
    hand: Color(0xFF66830F),
    other: Color(0xFF33382A),
    otherMark: Color(0xFFC9CDBB),
    act: Color(0xFFF3F6E8),
    onAct: Color(0xFF14160E),
    blue: Color(0xFF97A8FF),
    blueSoft: Color(0xFF1C2448),
    red: Color(0xFFFF806C),
    redSoft: Color(0xFF3A1912),
  );

  /// A finished day, in light and dark alike.
  ///
  /// Everything on it is drawn in ink, because the page itself is now the
  /// reps you did.
  static const AppTheme finished = AppTheme(
    brightness: Brightness.light,
    background: Color(0xFFC8F135),
    ink: Color(0xFF14160E),
    ink2: Color(0xFF465415),
    ink3: Color(0xFF465415),
    line: Color(0xFFAFD51F),
    slot: Color(0xFFAFD51F),
    slotMark: Color(0xFF7F9C14),
    panel: Color(0xFFAFD51F),
    lime: Color(0xFFC8F135),
    onLime: Color(0xFF14160E),
    onLime2: Color(0xFF465415),
    limeLine: Color(0xFFAFD51F),
    hand: Color(0xFF66830F),
    other: Color(0xFFAFD51F),
    otherMark: Color(0xFF14160E),
    act: Color(0xFF14160E),
    onAct: Color(0xFFFFFFFF),
    blue: Color(0xFF2E49EE),
    blueSoft: Color(0xFFE4E9FE),
    red: Color(0xFFA02410),
    redSoft: Color(0xFFFCE7E2),
  );

  /// The counting screen, which stays dark in a light room.
  ///
  /// The phone is flat on the floor and read from an arm's length away, so
  /// it needs the strongest contrast there is rather than the page colour.
  static const AppTheme floor = AppTheme(
    brightness: Brightness.dark,
    background: Color(0xFF11130C),
    ink: Color(0xFFF3F6E8),
    ink2: Color(0xFFB3B8A4),
    ink3: Color(0xFFB3B8A4),
    line: Color(0xFF2B2F22),
    slot: Color(0xFF262A1D),
    slotMark: Color(0xFF5B6249),
    panel: Color(0xFF191C13),
    lime: Color(0xFFC8F135),
    onLime: Color(0xFF14160E),
    onLime2: Color(0xFF465415),
    limeLine: Color(0xFFAFD51F),
    hand: Color(0xFF66830F),
    other: Color(0xFF33382A),
    otherMark: Color(0xFFC9CDBB),
    act: Color(0xFFF3F6E8),
    onAct: Color(0xFF14160E),
    blue: Color(0xFF97A8FF),
    blueSoft: Color(0xFF1C2448),
    red: Color(0xFFFF806C),
    redSoft: Color(0xFF3A1912),
  );

  /// Laid over the page behind a sheet.
  static const Color scrim = Color(0x9914160E);

  final Brightness brightness;
  final Color background;

  /// Words and numbers that matter.
  final Color ink;

  /// Supporting words.
  final Color ink2;

  /// Icons and hints that should stay out of the way.
  final Color ink3;

  /// The rule between two rows.
  final Color line;

  /// An empty lane, a quiet button, a field.
  final Color slot;

  /// The tick that marks a rep still to go, and the far half of "32/42".
  final Color slotMark;

  final Color panel;
  final Color lime;
  final Color onLime;
  final Color onLime2;

  /// A rule or a button drawn on top of lime.
  final Color limeLine;

  /// Reps added by hand.
  final Color hand;

  /// A friend's lane.
  final Color other;

  /// The marks inside a friend's lane.
  final Color otherMark;

  /// The main button.
  final Color act;
  final Color onAct;

  final Color blue;
  final Color blueSoft;
  final Color red;
  final Color redSoft;

  bool get isDark => brightness == Brightness.dark;

  /// Clock and battery drawn to be readable over [background].
  SystemUiOverlayStyle get overlayStyle => SystemUiOverlayStyle(
    statusBarColor: const Color(0x00000000),
    statusBarBrightness: brightness,
    statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
    systemNavigationBarColor: background,
    systemNavigationBarDividerColor: background,
    systemNavigationBarIconBrightness: isDark
        ? Brightness.light
        : Brightness.dark,
  );

  /// The colours of the page [context] is on.
  static AppTheme of(BuildContext context) =>
      AppThemeScope.maybeOf(context) ?? ofPhone(context);

  /// Light or dark, as the phone is set, whatever page this is asked from.
  static AppTheme ofPhone(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;

  /// The little of Material the app still leans on: route transitions, text
  /// selection and the date picker.
  ThemeData toMaterialTheme() {
    return ThemeData(
      brightness: brightness,
      fontFamily: AppType.family,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      splashFactory: NoSplash.splashFactory,
      highlightColor: const Color(0x00000000),
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: act,
        onPrimary: onAct,
        secondary: ink,
        onSecondary: background,
        error: red,
        onError: background,
        surface: background,
        onSurface: ink,
        onSurfaceVariant: ink2,
        outline: slotMark,
        outlineVariant: line,
        surfaceTint: const Color(0x00000000),
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: ink,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: ink,
        selectionColor: blueSoft,
        selectionHandleColor: blue,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}
