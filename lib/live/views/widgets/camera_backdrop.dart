//
//  pushlog
//  camera_backdrop.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';

/// What the front camera sees, filling the screen.
class CameraBackdrop extends StatelessWidget {
  const CameraBackdrop({required this.controller, super.key});

  final CameraController? controller;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final camera = controller;
    final size = camera?.value.previewSize;
    if (camera == null || !camera.value.isInitialized || size == null) {
      return ColoredBox(color: theme.slot);
    }
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          // Cameras give their size lying on their side, however they are
          // held.
          width: size.shortestSide,
          height: size.longestSide,
          child: CameraPreview(camera),
        ),
      ),
    );
  }
}
