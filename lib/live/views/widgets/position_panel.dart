//
//  pushlog
//  position_panel.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/button_size.dart';
import 'package:pushlog/core/views/widgets/button_tone.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/live/models/counting_step.dart';
import 'package:pushlog/live/state/counting/counting_bloc.dart';
import 'package:pushlog/live/views/widgets/camera_promise.dart';

/// Says the one thing to do next, and offers a way round it.
class PositionPanel extends StatelessWidget {
  const PositionPanel({super.key});

  /// Everything the panel can say, so it can be made tall enough for all of
  /// it. The buttons then stay where they are when the words change.
  static ({
    ({String title, String help}) floor,
    ({String title, String help}) lean,
    ({String title, String help}) high,
    ({String title, String help}) hold,
  })
  wordsIn(AppLocalizations l10n) => (
    floor: (title: l10n.positionFloorTitle, help: l10n.positionFloorHelp),
    lean: (title: l10n.positionLeanTitle, help: l10n.positionLeanHelp),
    high: (title: l10n.positionHighTitle, help: l10n.positionHighHelp),
    hold: (title: l10n.positionHoldTitle, help: l10n.positionHoldHelp),
  );

  static ({String title, String help}) wordsFor(
    CountingState state,
    AppLocalizations l10n,
  ) {
    final words = wordsIn(l10n);
    if (state.isFlat == false) return words.floor;
    if (state.step == CountingStep.opening || !state.hasFace) {
      return words.lean;
    }
    return state.isTooClose ? words.high : words.hold;
  }

  Widget buildWords(BuildContext context, ({String title, String help}) words) {
    final theme = AppTheme.of(context);
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(words.title, style: AppType.number(38, color: theme.ink)),
          const SizedBox(height: 4),
          Text(words.help, style: AppType.body(theme.ink2)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final bloc = context.read<CountingBloc>();
    return BlocBuilder<CountingBloc, CountingState>(
      buildWhen: (before, now) => wordsFor(before, l10n) != wordsFor(now, l10n),
      builder: (context, state) {
        final words = wordsFor(state, l10n);
        final all = wordsIn(l10n);
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: theme.background,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.sheet),
            ),
          ),
          child: SafeArea(
            top: false,
            bottom: false,
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppLayout.maxWidth,
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppLayout.side,
                    30,
                    AppLayout.side,
                    AppLayout.bottomInset(context) + 6,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Stack(
                        children: [
                          for (final other in [
                            all.floor,
                            all.lean,
                            all.high,
                            all.hold,
                          ])
                            Visibility(
                              visible: false,
                              maintainSize: true,
                              maintainAnimation: true,
                              maintainState: true,
                              child: buildWords(context, other),
                            ),
                          AnimatedSwitcher(
                            duration: AppMotion.duration(
                              context,
                              AppMotion.base,
                            ),
                            layoutBuilder: (current, previous) => Stack(
                              children: [...previous, ?current],
                            ),
                            child: Semantics(
                              key: ValueKey(words.title),
                              liveRegion: true,
                              child: buildWords(context, words),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: state.isFlat == false
                                ? PushlogButton(
                                    label: l10n.startAnyway,
                                    tone: ButtonTone.quiet,
                                    size: ButtonSize.medium,
                                    onPressed: () => bloc.add(
                                      const CountingTiltAccepted(),
                                    ),
                                  )
                                : PushlogButton(
                                    label: l10n.measureAgain,
                                    tone: ButtonTone.quiet,
                                    size: ButtonSize.medium,
                                    onPressed: () => bloc.add(
                                      const CountingMeasuredAgain(),
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: PushlogButton(
                              label: l10n.countByHand,
                              tone: ButtonTone.quiet,
                              size: ButtonSize.medium,
                              onPressed: () =>
                                  bloc.add(const CountingByHandChosen()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const CameraPromise(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
