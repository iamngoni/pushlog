//
//  pushlog
//  version_line.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/services/app_info_service.dart';
import 'package:pushlog/injection.dart';
import 'package:pushlog/l10n/l10n.dart';

/// Which Pushlog this is, for anyone reporting a problem with it.
class VersionLine extends StatefulWidget {
  const VersionLine({super.key});

  @override
  State<VersionLine> createState() => _VersionLineState();
}

class _VersionLineState extends State<VersionLine> {
  final ValueNotifier<AppInfo?> info = ValueNotifier(null);

  @override
  void initState() {
    super.initState();
    unawaited(load());
  }

  Future<void> load() async {
    final found = await getIt<AppInfoService>().load();
    if (mounted) info.value = found.fold((_) => null, (info) => info);
  }

  @override
  void dispose() {
    info.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    return ValueListenableBuilder<AppInfo?>(
      valueListenable: info,
      builder: (context, found, _) => Text(
        // Without the numbers there is nothing to say, but the line keeps
        // its place.
        found == null
            ? ''
            : context.l10n.appVersion(found.version, found.buildNumber),
        textAlign: TextAlign.center,
        style: AppType.detail(theme.ink2),
      ),
    );
  }
}
