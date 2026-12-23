//
//  pushlog
//  username_page.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/auth/views/widgets/claim_field.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/bottom_actions.dart';
import 'package:pushlog/core/views/widgets/page_body.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/core/views/widgets/pushlog_page.dart';
import 'package:pushlog/core/views/widgets/text_link.dart';
import 'package:pushlog/l10n/l10n.dart';

/// The name friends know someone by. Asked once, right after signing in.
class UsernamePage extends StatefulWidget {
  const UsernamePage({required this.state, super.key});

  final AuthNeedsUsername state;

  @override
  State<UsernamePage> createState() => _UsernamePageState();
}

class _UsernamePageState extends State<UsernamePage> {
  final TextEditingController typed = TextEditingController();

  bool get isBusy => widget.state.isSubmitting;

  void claim() {
    if (!ClaimField.isLongEnough(typed.text) || isBusy) return;
    unawaited(context.read<AuthCubit>().claimUsername(typed.text));
  }

  @override
  void dispose() {
    typed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: typed,
      builder: (context, value, _) {
        final name = value.text;
        return PushlogPage(
          bottom: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: BottomActions(
              child: PushlogButton(
                label: name.isEmpty
                    ? l10n.usernameUseEmpty
                    : l10n.usernameUse(name),
                isBusy: isBusy,
                onPressed: ClaimField.isLongEnough(name) ? claim : null,
              ),
            ),
          ),
          child: PageBody(
            top: 2,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextLink(
                  l10n.signOut,
                  onTap: () => unawaited(context.read<AuthCubit>().signOut()),
                ),
              ),
              const SizedBox(height: 18),
              Semantics(
                header: true,
                child: Text(
                  l10n.usernameTitle,
                  style: AppType.number(42, color: theme.ink, height: 1),
                ),
              ),
              const SizedBox(height: 8),
              Text(l10n.usernameHelp, style: AppType.body(theme.ink2)),
              const SizedBox(height: 26),
              ClaimField(
                controller: typed,
                isEnabled: !isBusy,
                problem: widget.state.message,
                onSubmitted: claim,
              ),
            ],
          ),
        );
      },
    );
  }
}
