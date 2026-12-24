//
//  pushlog
//  count_words.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/live/state/counting/counting_bloc.dart';

/// One short line under the count. Never more than one thing at a time.
class CountWords extends StatelessWidget {
  const CountWords({required this.state, required this.target, super.key});

  final CountingState state;
  final int? target;

  static ({String line, String? help}) wordsFor(
    CountingState state,
    AppLocalizations l10n, {
    int? target,
  }) {
    if (state.isPaused) {
      return (line: l10n.countPaused, help: l10n.countPausedHelp);
    }
    if (state.isFaceLost) {
      return (line: l10n.countLost, help: l10n.countLostHelp(state.reps));
    }
    if (state.isDown) return (line: l10n.countUp, help: null);
    if (target != null && state.reps >= target) {
      return (line: l10n.countSetFull, help: null);
    }
    if (!state.isByCamera) return (line: l10n.countTap, help: null);
    if (state.wasTooShallow) return (line: l10n.countShallow, help: null);
    return (line: l10n.countDown, help: null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final words = wordsFor(state, context.l10n, target: target);
    final help = words.help;
    return Semantics(
      container: true,
      liveRegion: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              words.line,
              style: AppType.text(
                27,
                color: theme.ink,
                weight: FontWeight.w600,
                height: 1.2,
              ),
            ),
            if (help != null)
              Text(help, style: AppType.text(18, color: theme.ink2)),
          ],
        ),
      ),
    );
  }
}
