//
//  pushlog
//  weight_link.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/press_feedback.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/weight/models/weight_math.dart';
import 'package:pushlog/weight/state/weight_cubit.dart';
import 'package:pushlog/weight/state/weight_state.dart';
import 'package:pushlog/weight/views/widgets/weight_words.dart';

/// The way from reps to weight.
class WeightLink extends StatelessWidget {
  const WeightLink({required this.day, required this.onOpen, super.key});

  final DateTime day;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    return BlocBuilder<WeightCubit, WeightState>(
      builder: (context, state) {
        final latest = state.entries.lastOrNull;
        final unit = state.settings.unit;
        final change = changeOver28Days(state.entries, asOf: day);
        final fact = latest == null
            ? l10n.weightLinkEmpty
            : formatWeight(latest.weightGrams, unit);
        final detail = latest == null
            ? l10n.weightLinkEmptyHelp
            : change == null
            ? l10n.weightTitle
            : l10n.weightLinkChange(
                weightChangeWords(change, unit, l10n, isSentence: false),
              );
        return PressFeedback(
          onTap: onOpen,
          scale: 0.99,
          semanticLabel: '$fact, $detail',
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppLayout.minTapTarget,
            ),
            decoration: BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(color: theme.line),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: theme.blue,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 9),
                Text(
                  fact,
                  style: AppType.meta(theme.ink, weight: FontWeight.w600),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.meta(theme.ink2),
                  ),
                ),
                const SizedBox(width: 10),
                Icon(AppIcons.right, size: 14, color: theme.ink2),
              ],
            ),
          ),
        );
      },
    );
  }
}
