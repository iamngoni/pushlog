//
//  pushlog
//  target_sheet.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/core/views/widgets/pushlog_sheet.dart';
import 'package:pushlog/core/views/widgets/rep_slider.dart';
import 'package:pushlog/core/views/widgets/square_button.dart';
import 'package:pushlog/l10n/l10n.dart';

/// Picks how many push-ups in a row a plan should end with.
class TargetSheet extends StatefulWidget {
  const TargetSheet({required this.best, required this.target, super.key});

  /// What someone can do now. A target is always more.
  final int best;
  final int target;

  static const int most = 999;

  /// The new target, or null when the sheet was put away.
  static Future<int?> ask(
    BuildContext context, {
    required int best,
    required int target,
  }) => PushlogSheet.show<int>(
    context,
    builder: (_) => TargetSheet(best: best, target: target),
  );

  @override
  State<TargetSheet> createState() => _TargetSheetState();
}

class _TargetSheetState extends State<TargetSheet> {
  int get fewest => (widget.best + 1).clamp(1, TargetSheet.most);

  late final ValueNotifier<int> target = ValueNotifier(
    widget.target.clamp(fewest, TargetSheet.most),
  );

  @override
  void dispose() {
    target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppLayout.side,
        6,
        AppLayout.side,
        12,
      ),
      child: ValueListenableBuilder<int>(
        valueListenable: target,
        builder: (context, reps, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.targetTitle,
                style: AppType.number(34, color: theme.ink, height: 1.05),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.targetHelp(widget.best),
              style: AppType.body(theme.ink2),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SquareButton(
                  icon: AppIcons.minus,
                  label: l10n.oneFewer,
                  width: 60,
                  height: 60,
                  onPressed: reps > fewest
                      ? () => target.value = reps - 1
                      : null,
                ),
                BigNumber(
                  '$reps',
                  size: 124,
                  spacing: -3,
                  aligned: true,
                  color: theme.ink,
                ),
                SquareButton(
                  icon: AppIcons.plus,
                  label: l10n.oneMore,
                  width: 60,
                  height: 60,
                  onPressed: reps < TargetSheet.most
                      ? () => target.value = reps + 1
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 22),
            RepSlider(
              reps: reps,
              minimum: fewest,
              label: l10n.planTarget,
              onChanged: (next) => target.value = next,
            ),
            const SizedBox(height: 18),
            PushlogButton(
              label: l10n.targetSave(reps),
              onPressed: () => Navigator.of(context).pop(reps),
            ),
          ],
        ),
      ),
    );
  }
}
