//
//  pushlog
//  device_frame.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';

import 'device.dart';
import 'status_icons_painter.dart';

/// A page of the app on the device it was drawn for, with the parts of the
/// screen that belong to the phone.
class DeviceFrame extends StatelessWidget {
  const DeviceFrame({
    required this.device,
    required this.isPageDark,
    required this.child,
    super.key,
  });

  final Device device;
  final bool isPageDark;
  final Widget child;

  static const Color edge = Color(0xFF0B0C08);

  @override
  Widget build(BuildContext context) {
    final page = device.page;
    final color = isPageDark
        ? const Color(0xFFFFFFFF)
        : const Color(0xFF000000);
    final clock = Text(
      '9:41',
      style: TextStyle(
        fontFamily: device == Device.android ? 'Roboto' : 'SF',
        fontVariations: const [FontVariation('wght', 600)],
        fontSize: switch (device) {
          Device.iphone => 17,
          Device.ipad => 15,
          Device.android => 15,
        },
        height: 1,
        color: color,
      ),
    );
    final icons = Transform.scale(
      scale: device == Device.iphone ? 1.12 : 1,
      child: CustomPaint(
        size: StatusIconsPainter.size,
        painter: StatusIconsPainter(color),
      ),
    );
    final screen = SizedBox.fromSize(
      size: page,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          size: page,
          padding: device.inset,
          viewPadding: device.inset,
        ),
        child: Stack(
          children: [
            Positioned.fill(child: child),
            ...switch (device) {
              Device.iphone => [
                Positioned(left: 51, top: 26, child: clock),
                Positioned(right: 34, top: 27, child: icons),
                Positioned(
                  top: 14,
                  left: (page.width - 124) / 2,
                  child: const DecoratedBox(
                    decoration: ShapeDecoration(
                      color: Color(0xFF000000),
                      shape: StadiumBorder(),
                    ),
                    child: SizedBox(width: 124, height: 36.5),
                  ),
                ),
              ],
              Device.ipad => [
                Positioned(left: 26, top: 10, child: clock),
                Positioned(right: 26, top: 11, child: icons),
              ],
              Device.android => [
                Positioned(left: 26, top: 14, child: clock),
                Positioned(right: 24, top: 14, child: icons),
                Positioned(
                  top: 9,
                  left: page.width / 2 - 11,
                  child: const DecoratedBox(
                    decoration: ShapeDecoration(
                      color: Color(0xFF000000),
                      shape: CircleBorder(),
                    ),
                    child: SizedBox.square(dimension: 22),
                  ),
                ),
              ],
            },
            Positioned(
              bottom: device == Device.android ? 10 : 8,
              left: 0,
              right: 0,
              child: Center(
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: color,
                    shape: const StadiumBorder(),
                  ),
                  child: SizedBox(
                    width: switch (device) {
                      Device.iphone => 140,
                      Device.ipad => 300,
                      Device.android => 108,
                    },
                    height: device == Device.android ? 4 : 5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: edge,
        borderRadius: BorderRadius.circular(device.corner),
      ),
      child: Padding(
        padding: EdgeInsets.all(device.bezel),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(device.corner - device.bezel),
          child: SizedBox(
            width: page.width * device.pageScale,
            height: page.height * device.pageScale,
            child: FittedBox(child: screen),
          ),
        ),
      ),
    );
  }
}
