//
//  pushlog
//  welcome_photo.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/rep_marks.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// Someone doing a push-up over a lit phone, with a set growing along the
/// bottom.
class WelcomePhoto extends StatelessWidget {
  const WelcomePhoto({super.key});

  static const String photo = 'assets/photos/welcome.webp';

  /// Height over width.
  static const double shape = 1376 / 768;

  /// Where the head starts and the phone ends, down the picture.
  static const double head = 0.323;
  static const double phone = 0.755;

  static const List<int> depths = [
    62, 70, 78, 83, 88, 92, 95, 97, //
    98, 96, 94, 91, 88, 84, 80, 76,
  ];

  /// How far down to slide the picture so the words sit on the wall, clear
  /// of the head.
  static double cropFor(Size size, double wordsEnd) {
    final height = math.max(size.height, size.width * shape);
    final spare = height - size.height;
    final centred = spare / 2;
    final clearsHead = head * height - wordsEnd;
    final showsPhone = phone * height - (size.height - marksHeight);
    return math
        .max(math.min(centred, clearsHead), math.min(showsPhone, clearsHead))
        .clamp(0, spare);
  }

  static const double marksHeight = 62;

  @override
  Widget build(BuildContext context) {
    const theme = AppTheme.light;
    final l10n = context.l10n;
    final top = MediaQuery.paddingOf(context).top;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final isShort = size.height < 480;
        final text = isShort ? 34.0 : 42.0;
        final start = top + 10;
        final crop = cropFor(size, start + text * 2 + 12);
        final height = math.max(size.height, size.width * shape);
        final marks = math.max(8, (size.width / 26).round());
        return ClipRect(
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: -crop,
                height: height,
                child: Image.asset(
                  photo,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
              Positioned(
                left: AppLayout.side,
                right: AppLayout.side,
                top: start,
                child: Semantics(
                  header: true,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.topLeft,
                    child: Text(
                      '${l10n.welcomeFirst}\n${l10n.welcomeSecond}',
                      textScaler: TextScaler.noScaling,
                      style: AppType.number(text, color: theme.ink, height: 1),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: RepMarks.single(
                  reps: [
                    for (var rep = 0; rep < marks; rep++)
                      RepMark.measured(depth: depths[rep % depths.length]),
                  ],
                  height: marksHeight,
                  pitch: (size.width - 13) / (marks - 1),
                  markWidth: 13,
                  color: theme.lime,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
