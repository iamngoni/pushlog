//
//  pushlog
//  position_view.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_radius.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/loading_marks.dart';
import 'package:pushlog/core/views/widgets/pushlog_page.dart';
import 'package:pushlog/core/views/widgets/square_button.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/live/models/count_request.dart';
import 'package:pushlog/live/models/counting_step.dart';
import 'package:pushlog/live/state/counting/counting_bloc.dart';
import 'package:pushlog/live/views/widgets/camera_backdrop.dart';
import 'package:pushlog/live/views/widgets/hold_ring.dart';
import 'package:pushlog/live/views/widgets/position_panel.dart';

/// Phone on the floor, face over it, and a ring that starts the count.
class PositionView extends StatelessWidget {
  const PositionView({required this.request, required this.onClose, super.key});

  final CountRequest request;
  final VoidCallback onClose;

  String titleIn(AppLocalizations l10n) => switch (request) {
    CountSet(:final number, :final target) =>
      target > 0
          ? l10n.countTitleSet(number, target)
          : l10n.countTitleSetOpen(number),
    CountExtra() => l10n.countTitleExtra,
    CountTest() || CountBaseline() => l10n.countTitleTest,
  };

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    // Most of a room's ceiling is pale, so the controls keep to dark words
    // on white whatever the phone is set to.
    const chip = Color(0xD9FFFFFF);
    const chipInk = Color(0xFF14160E);

    return PushlogPage(
      isFullBleed: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          BlocBuilder<CountingBloc, CountingState>(
            buildWhen: (before, now) => before.step != now.step,
            builder: (context, state) => CameraBackdrop(
              controller: state.step == CountingStep.opening
                  ? null
                  : context.read<CountingBloc>().preview,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 170,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      theme.background.withValues(alpha: 0.8),
                      theme.background.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            minimum: const EdgeInsets.only(top: AppLayout.leastTop),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppLayout.side,
                    2,
                    AppLayout.side,
                    0,
                  ),
                  child: Row(
                    children: [
                      SquareButton(
                        icon: AppIcons.close,
                        label: l10n.close,
                        fill: chip,
                        ink: chipInk,
                        onPressed: onClose,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            constraints: const BoxConstraints(
                              minHeight: AppLayout.minTapTarget,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: chip,
                              borderRadius: BorderRadius.circular(
                                AppRadius.smallButton,
                              ),
                            ),
                            child: Text(
                              titleIn(l10n),
                              style: AppType.meta(
                                chipInk,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: BlocBuilder<CountingBloc, CountingState>(
                    buildWhen: (before, now) =>
                        before.hold != now.hold || before.step != now.step,
                    builder: (context, state) => LayoutBuilder(
                      builder: (context, room) => Align(
                        alignment: const Alignment(0, 0.42),
                        child: state.step == CountingStep.opening
                            ? const LoadingMarks()
                            : HoldRing(
                                progress: state.hold,
                                size: (room.maxHeight - 24).clamp(80, 246),
                              ),
                      ),
                    ),
                  ),
                ),
                const PositionPanel(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
