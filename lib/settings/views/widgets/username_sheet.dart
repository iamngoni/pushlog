//
//  pushlog
//  username_sheet.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/app/app_routes.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/auth/views/widgets/claim_field.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/l10n/l10n.dart';

/// Trades one username for another.
class UsernameSheet extends StatefulWidget {
  const UsernameSheet({required this.current, super.key});

  final String current;

  @override
  State<UsernameSheet> createState() => _UsernameSheetState();
}

class _UsernameSheetState extends State<UsernameSheet> {
  late final TextEditingController typed = TextEditingController(
    text: widget.current,
  );
  final ValueNotifier<bool> isBusy = ValueNotifier(false);
  final ValueNotifier<String?> problem = ValueNotifier(null);

  bool get canSave =>
      ClaimField.isLongEnough(typed.text) &&
      typed.text != widget.current &&
      !isBusy.value;

  Future<void> save() async {
    if (!canSave) return;
    isBusy.value = true;
    problem.value = null;
    final wrong = await context.read<AuthCubit>().changeUsername(typed.text);
    if (!mounted) return;
    isBusy.value = false;
    problem.value = wrong;
    if (wrong == null) AppRoutes.close<void>(context);
  }

  @override
  void dispose() {
    typed.dispose();
    isBusy.dispose();
    problem.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppLayout.side,
        6,
        AppLayout.side,
        12,
      ),
      child: ListenableBuilder(
        listenable: Listenable.merge([typed, isBusy, problem]),
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.changeUsername,
                style: AppType.number(38, color: theme.ink),
              ),
            ),
            const SizedBox(height: 3),
            Text(l10n.changeUsernameHelp, style: AppType.body(theme.ink2)),
            const SizedBox(height: 18),
            ClaimField(
              controller: typed,
              isEnabled: !isBusy.value,
              problem: problem.value,
              onSubmitted: () => unawaited(save()),
            ),
            const SizedBox(height: 18),
            PushlogButton(
              label: typed.text.isEmpty
                  ? l10n.usernameUseEmpty
                  : l10n.usernameUse(typed.text),
              isBusy: isBusy.value,
              onPressed: canSave ? () => unawaited(save()) : null,
            ),
          ],
        ),
      ),
    );
  }
}
