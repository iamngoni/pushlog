//
//  pushlog
//  race_offline.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/button_size.dart';
import 'package:pushlog/core/views/widgets/button_tone.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/l10n/l10n.dart';

/// In place of the race when there is no signal to fetch it with.
class RaceOffline extends StatelessWidget {
  const RaceOffline({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.raceOffline, style: AppType.action(theme.ink)),
              Text(l10n.raceOfflineDetail, style: AppType.detail(theme.ink2)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        PushlogButton(
          label: l10n.tryAgain,
          size: ButtonSize.small,
          tone: ButtonTone.quiet,
          expand: false,
          onPressed: onRetry,
        ),
      ],
    );
  }
}
