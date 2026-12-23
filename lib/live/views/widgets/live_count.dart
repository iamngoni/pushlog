//
//  pushlog
//  live_count.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/views/widgets/app_theme_scope.dart';
import 'package:pushlog/core/views/widgets/pushlog_page.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/live/models/count_request.dart';
import 'package:pushlog/live/models/live_layout.dart';
import 'package:pushlog/live/state/counting/counting_bloc.dart';
import 'package:pushlog/live/views/widgets/count_figure.dart';
import 'package:pushlog/live/views/widgets/count_words.dart';
import 'package:pushlog/live/views/widgets/depth_rings_painter.dart';
import 'package:pushlog/live/views/widgets/floor_button.dart';
import 'package:pushlog/live/views/widgets/live_marks.dart';
import 'package:pushlog/live/views/widgets/live_readings.dart';

/// The screen that lies on the floor during a set.
///
/// Dark while your arms are straight, and lime the moment you are deep
/// enough, so the answer to "was that low enough?" is a change in the light
/// and not something to read.
class LiveCount extends StatelessWidget {
  const LiveCount({required this.request, super.key});

  final CountRequest request;

  /// The count while it is not moving: paused, or nobody is there.
  static const Color asleep = Color(0xFF3D4232);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CountingBloc, CountingState>(
      // The disc and the clock listen for themselves. They change many times
      // a second, and nothing else here does.
      buildWhen: (before, now) =>
          before.copyWith(closeness: 0, elapsed: Duration.zero) !=
          now.copyWith(closeness: 0, elapsed: Duration.zero),
      builder: (context, state) {
        final isAsleep = state.isPaused || state.isFaceLost;
        final isDown = state.isDown && !isAsleep;
        return AppThemeScope(
          theme: isDown ? AppTheme.finished : AppTheme.floor,
          child: PushlogPage(
            isFullBleed: true,
            fade: AppMotion.instant,
            child: LayoutBuilder(
              builder: (context, constraints) => buildFace(
                context,
                state,
                LiveLayout.of(
                  constraints.biggest,
                  padding: MediaQuery.paddingOf(context),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget buildFace(
    BuildContext context,
    CountingState state,
    LiveLayout layout,
  ) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final bloc = context.read<CountingBloc>();
    final isAsleep = state.isPaused || state.isFaceLost;
    final isDown = state.isDown && !isAsleep;
    final numberColour = isAsleep
        ? asleep
        : isDown
        ? theme.ink
        : theme.lime;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (state.isByCamera && !state.isPaused)
          CustomPaint(
            painter: isDown
                ? DepthRingsPainter(
                    centre: layout.figure.center,
                    radii: [
                      for (final radius in const [200.0, 280.0, 370.0])
                        radius * layout.scale,
                    ],
                    color: theme.limeLine,
                    thickness: 2,
                    isDashed: false,
                  )
                : DepthRingsPainter(
                    centre: layout.figure.center,
                    radii: [layout.ring / 2],
                    color: state.isFaceLost ? theme.ink : theme.lime,
                    thickness: state.isFaceLost ? 5 : 2.5,
                    isDashed: true,
                  ),
          ),
        Positioned.fromRect(
          rect: layout.figure,
          child: BlocSelector<CountingBloc, CountingState, double>(
            selector: (state) => state.closeness,
            builder: (context, closeness) => CountFigure(
              reps: state.reps,
              color: numberColour,
              behind: theme.background,
              disc: state.isByCamera && !isAsleep && !isDown
                  ? layout.discFor(closeness)
                  : null,
            ),
          ),
        ),
        Positioned.fromRect(
          rect: layout.readings,
          child: LiveReadings(heartRate: state.heartRate),
        ),
        Positioned.fromRect(
          rect: layout.words,
          child: CountWords(state: state, target: request.target),
        ),
        Positioned.fromRect(
          rect: layout.marks,
          child: LiveMarks(
            target: request.target,
            height: layout.marks.height,
          ),
        ),
        // Over everything but the buttons, so a nose can find it.
        if (!state.isByCamera && !state.isPaused)
          Positioned.fromRect(
            rect: layout.tapArea,
            child: Semantics(
              button: true,
              label: l10n.countTap,
              onTap: () => bloc.add(const CountingRepsAdded(1)),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapDown: (_) => bloc.add(const CountingRepsAdded(1)),
              ),
            ),
          ),
        Positioned.fromRect(
          rect: layout.buttons,
          child: Row(
            children: [
              Expanded(
                child: state.isPaused
                    ? FloorButton(
                        icon: AppIcons.play,
                        label: l10n.resume,
                        onPressed: () => bloc.add(const CountingResumed()),
                      )
                    : FloorButton(
                        icon: AppIcons.pause,
                        label: l10n.pause,
                        onPressed: () => bloc.add(const CountingPaused()),
                      ),
              ),
              const SizedBox(width: AppLayout.side / 2),
              Expanded(
                child: FloorButton(
                  icon: AppIcons.flag,
                  label: request is CountBaseline || request is CountTest
                      ? l10n.endTest
                      : l10n.endSet,
                  onPressed: () => bloc.add(const CountingEnded()),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
