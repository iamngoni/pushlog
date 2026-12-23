//
//  pushlog
//  live_readings.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/live/state/counting/counting_bloc.dart';

/// How long the set has taken, and a pulse when there is a watch to read it.
class LiveReadings extends StatelessWidget {
  const LiveReadings({required this.heartRate, super.key});

  final int? heartRate;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final pulse = heartRate;
    return Row(
      children: [
        BlocSelector<CountingBloc, CountingState, String>(
          selector: (state) => formatStopwatch(state.elapsed),
          builder: (context, time) => BigNumber(
            time,
            size: 36,
            color: theme.ink,
            semanticsLabel: l10n.timeSpoken(time),
          ),
        ),
        const Spacer(),
        if (pulse != null) ...[
          Icon(
            AppIcons.heart,
            size: 24,
            // On lime the page is already shouting.
            color: theme.isDark ? theme.red : theme.ink,
          ),
          const SizedBox(width: 7),
          BigNumber(
            '$pulse',
            size: 36,
            color: theme.ink,
            semanticsLabel: l10n.heartRateSpoken(pulse),
          ),
        ],
      ],
    );
  }
}
