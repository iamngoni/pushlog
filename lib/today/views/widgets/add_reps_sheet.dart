//
//  pushlog
//  add_reps_sheet.dart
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
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';
import 'package:pushlog/core/views/widgets/button_tone.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/core/views/widgets/rep_slider.dart';
import 'package:pushlog/l10n/l10n.dart';

/// Reps outside the plan: on a rest day, or after the day is finished.
class AddRepsSheet extends StatefulWidget {
  const AddRepsSheet({
    required this.repsToday,
    required this.onAdd,
    required this.onCount,
    this.suggested = 10,
    super.key,
  });

  final int repsToday;
  final ValueChanged<int> onAdd;

  /// Opens the camera instead.
  final VoidCallback onCount;

  final int suggested;

  @override
  State<AddRepsSheet> createState() => _AddRepsSheetState();
}

class _AddRepsSheetState extends State<AddRepsSheet> {
  late final ValueNotifier<int> reps = ValueNotifier(widget.suggested);

  @override
  void dispose() {
    reps.dispose();
    super.dispose();
  }

  void add() {
    widget.onAdd(reps.value);
    Navigator.of(context).pop();
  }

  void count() {
    Navigator.of(context).pop();
    widget.onCount();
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
        valueListenable: reps,
        builder: (context, chosen, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.addRepsTitle,
                style: AppType.number(38, color: theme.ink),
              ),
            ),
            const SizedBox(height: 3),
            Text(l10n.addRepsHelp, style: AppType.body(theme.ink2)),
            const SizedBox(height: 26),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ExcludeSemantics(
                  child: BigNumber(
                    '$chosen',
                    size: 150,
                    spacing: -3,
                    color: theme.ink,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.extraRepsMakes,
                        style: AppType.meta(theme.ink2),
                      ),
                      const SizedBox(height: 6),
                      BigNumber(
                        l10n.repsLoggedToday(
                          formatCount(widget.repsToday + chosen),
                        ),
                        size: 31,
                        color: theme.ink,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            RepSlider(
              reps: chosen,
              label: l10n.addByHand,
              isDone: true,
              onChanged: (next) => reps.value = next,
            ),
            const SizedBox(height: 18),
            PushlogButton(label: l10n.addRepsAction(chosen), onPressed: add),
            const SizedBox(height: 10),
            PushlogButton(
              label: l10n.countThem,
              icon: AppIcons.phoneCamera,
              tone: ButtonTone.quiet,
              onPressed: count,
            ),
          ],
        ),
      ),
    );
  }
}
