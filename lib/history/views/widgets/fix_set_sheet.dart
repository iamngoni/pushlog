//
//  pushlog
//  fix_set_sheet.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/core/views/widgets/rep_slider.dart';
import 'package:pushlog/core/views/widgets/square_button.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// Puts the count of a saved set right.
class FixSetSheet extends StatefulWidget {
  const FixSetSheet({required this.session, required this.number, super.key});

  final WorkoutSession session;

  /// Which set of the day, counted from 1.
  final int number;

  @override
  State<FixSetSheet> createState() => _FixSetSheetState();
}

class _FixSetSheetState extends State<FixSetSheet> {
  late final ValueNotifier<int> reps = ValueNotifier(widget.session.reps);

  @override
  void dispose() {
    reps.dispose();
    super.dispose();
  }

  void save() {
    context.read<WorkoutBloc>().add(
      UpdateSessionRepsEvent(sessionId: widget.session.id, reps: reps.value),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final session = widget.session;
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
                l10n.fixSetTitle,
                style: AppType.number(38, color: theme.ink),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              l10n.fixSetHelp(session.reps, formatClock(context, session.date)),
              style: AppType.body(theme.ink2),
            ),
            const SizedBox(height: 26),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: ExcludeSemantics(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.bottomLeft,
                      child: BigNumber(
                        '$chosen',
                        size: 150,
                        spacing: -3,
                        color: theme.ink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SquareButton(
                  icon: AppIcons.minus,
                  label: l10n.oneFewer,
                  width: 62,
                  height: 52,
                  radius: AppRadius.mediumButton,
                  onPressed: chosen > 1 ? () => reps.value = chosen - 1 : null,
                ),
                const SizedBox(width: 8),
                SquareButton(
                  icon: AppIcons.plus,
                  label: l10n.oneMore,
                  width: 62,
                  height: 52,
                  radius: AppRadius.mediumButton,
                  onPressed: () => reps.value = chosen + 1,
                ),
              ],
            ),
            const SizedBox(height: 14),
            RepSlider(
              reps: chosen,
              label: l10n.fixSetTitle,
              isDone: true,
              onChanged: (next) => reps.value = next,
            ),
            const SizedBox(height: 18),
            PushlogButton(label: l10n.fixSetSave(chosen), onPressed: save),
          ],
        ),
      ),
    );
  }
}
