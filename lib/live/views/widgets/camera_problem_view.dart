//
//  pushlog
//  camera_problem_view.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/button_tone.dart';
import 'package:pushlog/core/views/widgets/page_body.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/core/views/widgets/pushlog_page.dart';
import 'package:pushlog/core/views/widgets/square_button.dart';
import 'package:pushlog/injection.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/live/models/camera_problem.dart';
import 'package:pushlog/live/state/counting/counting_bloc.dart';
import 'package:pushlog/live/views/widgets/camera_promise.dart';
import 'package:pushlog/platform/phone/phone_service.dart';

/// Says why there is no picture, and offers the two ways on from there.
class CameraProblemView extends StatelessWidget {
  const CameraProblemView({
    required this.problem,
    required this.onClose,
    super.key,
  });

  final CameraProblem problem;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final isDenied = problem == CameraProblem.denied;
    void countByHand() =>
        context.read<CountingBloc>().add(const CountingByHandChosen());

    return PushlogPage(
      child: PageBody(
        top: 2,
        footer: Column(
          children: [
            if (isDenied) ...[
              PushlogButton(
                label: l10n.openSettings,
                onPressed: () => getIt<PhoneService>().openSettings(),
              ),
              const SizedBox(height: 10),
            ],
            PushlogButton(
              label: l10n.countByHand,
              tone: isDenied ? ButtonTone.quiet : ButtonTone.main,
              onPressed: countByHand,
            ),
            if (isDenied) ...[
              const SizedBox(height: 14),
              const CameraPromise(),
            ],
          ],
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: SquareButton(
              icon: AppIcons.close,
              label: l10n.close,
              onPressed: onClose,
            ),
          ),
          const SizedBox(height: AppLayout.side * 3),
          Align(
            alignment: Alignment.centerLeft,
            child: Icon(AppIcons.camera, size: 40, color: theme.ink),
          ),
          const SizedBox(height: 16),
          Text(
            isDenied ? l10n.cameraDeniedTitle : l10n.cameraMissingTitle,
            style: AppType.number(42, color: theme.ink),
          ),
          const SizedBox(height: 10),
          Text(
            isDenied ? l10n.cameraDeniedHelp : l10n.cameraMissingHelp,
            style: AppType.body(theme.ink2),
          ),
        ],
      ),
    );
  }
}
