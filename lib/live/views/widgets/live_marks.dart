//
//  pushlog
//  live_marks.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/views/widgets/rep_marks.dart';
import 'package:pushlog/live/state/counting/counting_bloc.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// The set so far, one mark a rep, with the one happening now in olive.
class LiveMarks extends StatefulWidget {
  const LiveMarks({required this.target, required this.height, super.key});

  final int? target;
  final double height;

  /// Places drawn when there is no number to aim for.
  static const int openPlaces = 10;

  @override
  State<LiveMarks> createState() => _LiveMarksState();
}

class _LiveMarksState extends State<LiveMarks>
    with SingleTickerProviderStateMixin {
  late final AnimationController growth = AnimationController(
    vsync: this,
    value: 1,
  );

  @override
  void dispose() {
    growth.dispose();
    super.dispose();
  }

  void grow() {
    growth.duration = AppMotion.duration(context, AppMotion.base);
    unawaited(growth.forward(from: 0));
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    return BlocConsumer<CountingBloc, CountingState>(
      listenWhen: (before, now) => now.reps > before.reps,
      // A counted rep was already standing there in olive.
      listener: (_, state) {
        if (!state.isByCamera) grow();
      },
      buildWhen: (before, now) =>
          before.reps != now.reps ||
          before.isDown != now.isDown ||
          (now.isDown && before.closeness != now.closeness),
      builder: (context, state) {
        final isDown = state.isDown && !state.isPaused && !state.isFaceLost;
        final done = state.reps + (isDown ? 1 : 0);
        final places = math.max(widget.target ?? LiveMarks.openPlaces, done);
        return RepMarks.single(
          height: widget.height,
          tickHeight: 5,
          color: theme.isDark ? theme.lime : theme.ink,
          newest: isDown ? state.reps : null,
          newestColor: theme.slotMark,
          growth: growth,
          reps: [
            ...state.marks,
            if (isDown)
              RepMark.measured(depth: ((state.closeness - 1) * 100).round()),
            for (var rep = done; rep < places; rep++) RepMark.toGo,
          ],
        );
      },
    );
  }
}
