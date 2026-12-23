//
//  pushlog
//  picture_canvas.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_type.dart';

import 'device.dart';
import 'device_frame.dart';
import 'picture.dart';

/// A picture as the store gets it: the words, and the app under them.
class PictureCanvas extends StatelessWidget {
  const PictureCanvas({
    required this.picture,
    required this.device,
    required this.child,
    super.key,
  });

  final Picture picture;
  final Device device;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = picture.theme;
    final detail = device.detail;
    return ColoredBox(
      color: picture.ground ?? theme.slot,
      child: Stack(
        children: [
          Positioned(
            left: device.margin,
            right: device.margin - 20,
            top: device.top,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.wordsFor(
                    device.isWide
                        ? picture.title.replaceAll('\n', ' ')
                        : picture.title,
                  ),
                  style: AppType.number(
                    device.title,
                    color: theme.ink,
                    height: 0.98,
                  ),
                ),
                if (detail != null) ...[
                  SizedBox(height: detail * 0.55),
                  Text(
                    device.wordsFor(picture.detail),
                    style: AppType.text(detail, color: theme.ink2),
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            left: (device.canvas.width - device.frame) / 2,
            bottom: device.margin * 0.8,
            child: DeviceFrame(
              device: device,
              isPageDark: picture.isPageDark,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
