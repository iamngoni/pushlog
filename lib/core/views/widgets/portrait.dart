//
//  pushlog
//  portrait.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/material.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';

/// Someone's photo, or their initials until there is one.
class Portrait extends StatelessWidget {
  const Portrait({
    required this.initials,
    this.photoUrl,
    this.size = usualSize,
    super.key,
  });

  final String initials;
  final String? photoUrl;
  final double size;

  static const double usualSize = 40;

  /// Google hands out a 96 pixel photo unless asked for more.
  static String? sharpUrl(String? url, int pixels) {
    final trimmed = url?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.isScheme('https')) return null;
    if (!uri.host.endsWith('googleusercontent.com')) return trimmed;
    return trimmed.replaceFirst(RegExp(r'=s\d+(-c)?$'), '=s$pixels-c');
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final pixels = (size * MediaQuery.devicePixelRatioOf(context)).ceil();
    final url = sharpUrl(photoUrl, pixels);
    final letters = Center(
      child: Text(
        initials.isEmpty ? '?' : initials.toUpperCase(),
        maxLines: 1,
        textScaler: TextScaler.noScaling,
        style: AppType.text(
          size * 0.36,
          color: theme.otherMark,
          weight: FontWeight.w600,
          height: 1,
        ),
      ),
    );

    // The name is always written beside it.
    return ExcludeSemantics(
      child: ClipOval(
        child: ColoredBox(
          color: theme.other,
          child: SizedBox.square(
            dimension: size,
            child: url == null
                ? letters
                : Image.network(
                    url,
                    fit: BoxFit.cover,
                    cacheWidth: pixels,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) => letters,
                    frameBuilder: (_, child, frame, isInstant) =>
                        isInstant || frame != null ? child : letters,
                  ),
          ),
        ),
      ),
    );
  }
}
