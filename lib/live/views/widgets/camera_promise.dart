//
//  pushlog
//  camera_promise.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/views/widgets/lock_note.dart';
import 'package:pushlog/l10n/l10n.dart';

/// Said wherever the camera is asked for.
class CameraPromise extends StatelessWidget {
  const CameraPromise({super.key});

  @override
  Widget build(BuildContext context) =>
      LockNote(context.l10n.cameraPrivate, isCentred: true);
}
