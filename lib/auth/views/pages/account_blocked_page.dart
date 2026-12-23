//
//  pushlog
//  account_blocked_page.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/bottom_actions.dart';
import 'package:pushlog/core/views/widgets/button_tone.dart';
import 'package:pushlog/core/views/widgets/inline_problem.dart';
import 'package:pushlog/core/views/widgets/page_body.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/core/views/widgets/pushlog_page.dart';
import 'package:pushlog/l10n/l10n.dart';

/// Signed in, but the account behind it could not be reached.
class AccountBlockedPage extends StatelessWidget {
  const AccountBlockedPage({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final auth = context.read<AuthCubit>();
    return PushlogPage(
      bottom: BottomActions(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PushlogButton(
              label: l10n.tryAgain,
              icon: AppIcons.again,
              onPressed: () => unawaited(auth.retryBootstrap()),
            ),
            const SizedBox(height: 10),
            PushlogButton(
              label: l10n.signOut,
              tone: ButtonTone.quiet,
              onPressed: () => unawaited(auth.signOut()),
            ),
          ],
        ),
      ),
      child: PageBody(
        top: 64,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.blockedTitle,
              style: AppType.number(42, color: theme.ink, height: 1),
            ),
          ),
          const SizedBox(height: 8),
          Text(l10n.blockedHelp, style: AppType.body(theme.ink2)),
          const SizedBox(height: 18),
          InlineProblem(message),
        ],
      ),
    );
  }
}
