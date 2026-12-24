//
//  pushlog
//  share_text.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';

/// Opens the phone's share sheet, from the control that was tapped.
///
/// An iPad draws the sheet as a bubble and will not show it at all without
/// knowing where to point.
Future<void> shareText(BuildContext context, String text) async {
  await SharePlus.instance.share(
    ShareParams(text: text, sharePositionOrigin: shareOriginOf(context)),
  );
}

Rect? shareOriginOf(BuildContext context) {
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.hasSize) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}
