//
//  pushlog
//  open_link.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/services/external_links.dart';
import 'package:pushlog/core/views/widgets/notice.dart';
import 'package:pushlog/l10n/l10n.dart';

/// Opens one of our own pages in the browser, and says where to find it by
/// hand if the phone will not.
Future<void> openLink(BuildContext context, Uri uri) async {
  final isOpen = await openPushlogLink(uri);
  if (isOpen || !context.mounted) return;
  Notice.problem(
    context,
    context.l10n.linkFailed,
    detail: context.l10n.linkFailedHelp,
  );
}
