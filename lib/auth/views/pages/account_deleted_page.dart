//
//  pushlog
//  account_deleted_page.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/24.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/auth/models/account_deletion.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/bottom_actions.dart';
import 'package:pushlog/core/views/widgets/button_tone.dart';
import 'package:pushlog/core/views/widgets/notice.dart';
import 'package:pushlog/core/views/widgets/page_body.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/core/views/widgets/pushlog_page.dart';
import 'package:pushlog/l10n/l10n.dart';

/// Signed in to an account that is gone from the server. It was deleted on
/// another phone, or the signal went before this one was done.
class AccountDeletedPage extends StatefulWidget {
  const AccountDeletedPage({super.key});

  @override
  State<AccountDeletedPage> createState() => _AccountDeletedPageState();
}

class _AccountDeletedPageState extends State<AccountDeletedPage> {
  final ValueNotifier<bool> isDeleting = ValueNotifier(false);

  Future<void> finish() async {
    final l10n = context.l10n;
    final auth = context.read<AuthCubit>();
    isDeleting.value = true;
    final outcome = await auth.deleteAccount();
    if (!mounted) return;
    isDeleting.value = false;
    switch (outcome) {
      case AccountDeletion.done || AccountDeletion.backedOut:
        break;
      case AccountDeletion.failed || AccountDeletion.unfinished:
        Notice.problem(
          context,
          l10n.deleteFailed,
          detail: l10n.deleteFailedHelp,
        );
      case AccountDeletion.startedAgain:
        Notice.show(
          context,
          l10n.startedAgain,
          detail: l10n.startedAgainHelp,
        );
        await auth.retryBootstrap();
    }
  }

  @override
  void dispose() {
    isDeleting.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final auth = context.read<AuthCubit>();
    return PushlogPage(
      bottom: BottomActions(
        child: ValueListenableBuilder(
          valueListenable: isDeleting,
          builder: (context, isBusy, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PushlogButton(
                label: isBusy ? l10n.deleting : l10n.finishDeleting,
                tone: ButtonTone.removeForGood,
                isBusy: isBusy,
                onPressed: () => unawaited(finish()),
              ),
              const SizedBox(height: 10),
              PushlogButton(
                label: l10n.signOut,
                tone: ButtonTone.quiet,
                onPressed: isBusy ? null : () => unawaited(auth.signOut()),
              ),
            ],
          ),
        ),
      ),
      child: PageBody(
        top: 64,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.deletedTitle,
              style: AppType.number(42, color: theme.ink, height: 1),
            ),
          ),
          const SizedBox(height: 8),
          Text(l10n.deletedHelp, style: AppType.body(theme.ink2)),
          const SizedBox(height: 14),
          Text(l10n.deletedLeft, style: AppType.body(theme.ink2)),
        ],
      ),
    );
  }
}
