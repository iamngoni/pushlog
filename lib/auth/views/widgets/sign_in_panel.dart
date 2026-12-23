//
//  pushlog
//  sign_in_panel.dart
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
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/services/external_links.dart';
import 'package:pushlog/core/services/open_link.dart';
import 'package:pushlog/core/views/widgets/button_tone.dart';
import 'package:pushlog/core/views/widgets/google_glyph.dart';
import 'package:pushlog/core/views/widgets/inline_problem.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/core/views/widgets/pushlog_logo.dart';
import 'package:pushlog/core/views/widgets/text_link.dart';
import 'package:pushlog/l10n/l10n.dart';

/// The two ways to sign in, and what others will see of you if you do.
class SignInPanel extends StatelessWidget {
  const SignInPanel({
    required this.offersApple,
    required this.problem,
    super.key,
  });

  final bool offersApple;

  /// Why the last try did not work.
  final String? problem;

  String? problemIn(AppLocalizations l10n) {
    final text = problem;
    if (text == null || text.isEmpty) return null;
    return text.contains('GIDCLIENTID') ? l10n.googleNotReady : text;
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final auth = context.read<AuthCubit>();
    final wrong = problemIn(l10n);
    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppLayout.maxWidth),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppLayout.side,
              18,
              AppLayout.side,
              6,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const PushlogLogo(),
                    const SizedBox(width: 9),
                    Text(
                      'Pushlog',
                      style: AppType.number(29, color: theme.ink),
                    ),
                  ],
                ),
                if (wrong != null) ...[
                  const SizedBox(height: 10),
                  InlineProblem(wrong),
                ],
                const SizedBox(height: 10),
                if (offersApple) ...[
                  PushlogButton(
                    label: l10n.continueWithApple,
                    icon: AppIcons.apple,
                    onPressed: () => unawaited(auth.signInWithApple()),
                  ),
                  const SizedBox(height: 10),
                ],
                PushlogButton(
                  label: l10n.continueWithGoogle,
                  leading: const GoogleGlyph(),
                  tone: ButtonTone.quiet,
                  onPressed: () => unawaited(auth.signInWithGoogle()),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.welcomePrivacy,
                  textAlign: TextAlign.center,
                  style: AppType.note(theme.ink2),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 22,
                  children: [
                    TextLink(
                      l10n.privacyPolicy,
                      onTap: () => unawaited(
                        openLink(context, PushlogLinks.privacy),
                      ),
                    ),
                    TextLink(
                      l10n.termsOfUse,
                      onTap: () => unawaited(
                        openLink(context, PushlogLinks.terms),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
