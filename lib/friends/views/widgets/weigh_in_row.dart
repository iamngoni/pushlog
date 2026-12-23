//
//  pushlog
//  weigh_in_row.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';
import 'package:pushlog/core/views/widgets/portrait.dart';
import 'package:pushlog/friends/views/widgets/trend_painter.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/weight/models/data/weight_entry.dart';
import 'package:pushlog/weight/models/data/weight_settings.dart';
import 'package:pushlog/weight/models/weight_math.dart';

/// Which way a friend's weight has gone, and no more than they share.
class WeighInRow extends StatelessWidget {
  const WeighInRow({
    required this.friend,
    required this.photoUrl,
    required this.unit,
    required this.slope,
    required this.hasRule,
    super.key,
  });

  final FriendWeighIn friend;
  final String? photoUrl;
  final WeightUnit unit;

  /// From -1 to 1, against the largest change on the board.
  final double slope;
  final bool hasRule;

  String detailFor(AppLocalizations l10n) {
    final goal = switch (friend.goal) {
      'lose' => l10n.weighInLosing,
      'gain' => l10n.weighInGaining,
      _ => l10n.weighInHolding,
    };
    final latest = friend.latestWeightGrams;
    return latest == null
        ? l10n.weighInCount(goal, friend.weighInCount)
        : l10n.weighInAt(goal, formatWeight(latest, unit));
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final name = friend.username ?? friend.displayName ?? '';
    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          border: hasRule
              ? Border(bottom: BorderSide(color: theme.line))
              : null,
        ),
        child: Row(
          children: [
            Portrait(
              initials: name.isEmpty ? '' : name.substring(0, 1),
              photoUrl: photoUrl,
              size: 30,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.row(theme.ink),
                  ),
                  Text(
                    detailFor(l10n),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.detail(theme.ink2),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ExcludeSemantics(
              child: CustomPaint(
                size: const Size(58, 24),
                painter: TrendPainter(slope: slope, color: theme.blue),
              ),
            ),
            SizedBox(
              width: 82,
              child: Align(
                alignment: Alignment.centerRight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: BigNumber(
                    formatSignedChange(friend.signedChangeGrams, unit),
                    size: 20.5,
                    color: theme.ink,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
