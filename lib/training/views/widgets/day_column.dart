//
//  pushlog
//  day_column.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_haptics.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/press_feedback.dart';
import 'package:pushlog/core/views/widgets/rep_marks.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// One day of the week, as tall as the page allows. Tapping it turns a rest
/// day into a training day and back.
class DayColumn extends StatelessWidget {
  const DayColumn({
    required this.weekday,
    required this.isTraining,
    required this.sets,
    required this.repsPerSet,
    required this.onTap,
    super.key,
  });

  /// 1 for Monday to 7 for Sunday.
  final int weekday;
  final bool isTraining;
  final int sets;
  final int repsPerSet;
  final VoidCallback onTap;

  /// Below this the sets stop fitting between the tick and the name.
  static const double roomForSets = 250;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    // 5 January 2026 is a Monday.
    final date = DateTime(2026, 1, 4 + weekday);
    final ink = isTraining ? theme.onAct : theme.ink;
    return PressFeedback(
      onTap: onTap,
      haptic: AppHaptics.tick,
      selected: isTraining,
      semanticLabel: isTraining
          ? l10n.dayTrainingSpoken(formatDayName(date), sets * repsPerSet)
          : l10n.dayRestSpoken(formatDayName(date)),
      child: AnimatedContainer(
        duration: AppMotion.duration(context, AppMotion.fast),
        curve: AppMotion.settle,
        padding: const EdgeInsets.only(top: 14, bottom: 13),
        decoration: BoxDecoration(
          color: isTraining ? theme.act : theme.slot,
          borderRadius: BorderRadius.circular(16),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            children: [
              Icon(
                isTraining ? AppIcons.check : AppIcons.plus,
                size: 17,
                color: isTraining ? theme.onAct : theme.ink2,
              ),
              Expanded(
                child: isTraining
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (constraints.maxHeight >= roomForSets)
                            for (var set = 0; set < sets; set++) ...[
                              SizedBox(
                                width: 36,
                                child: RepMarks.single(
                                  reps: List.filled(
                                    repsPerSet,
                                    RepMark.counted,
                                  ),
                                  height: 26,
                                  flatHeight: 1,
                                  color: theme.onAct,
                                ),
                              ),
                              const SizedBox(height: 9),
                            ],
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${sets * repsPerSet}',
                              textScaler: TextScaler.noScaling,
                              style: AppType.number(27, color: theme.onAct),
                            ),
                          ),
                        ],
                      )
                    : Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            l10n.dayRest,
                            style: AppType.text(14.5, color: theme.ink2),
                          ),
                        ),
                      ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  formatWeekday(date),
                  style: AppType.text(
                    16,
                    color: ink,
                    weight: isTraining ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
