//
//  pushlog
//  account_group.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/app/app_routes.dart';
import 'package:pushlog/auth/models/account_deletion.dart';
import 'package:pushlog/auth/models/user_profile.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/views/widgets/confirm_sheet.dart';
import 'package:pushlog/core/views/widgets/ledger_row.dart';
import 'package:pushlog/core/views/widgets/notice.dart';
import 'package:pushlog/core/views/widgets/section_heading.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/settings/views/widgets/legal_sheet.dart';

/// Who is signed in, and the ways out.
class AccountGroup extends StatefulWidget {
  const AccountGroup({required this.profile, super.key});

  final UserProfile profile;

  @override
  State<AccountGroup> createState() => _AccountGroupState();
}

class _AccountGroupState extends State<AccountGroup> {
  /// Both take a moment, and nothing here can be tapped again until they are
  /// done. Each row only speaks for itself: nobody signing out should read
  /// that something is being deleted.
  final ValueNotifier<bool> isSigningOut = ValueNotifier(false);
  final ValueNotifier<bool> isDeleting = ValueNotifier(false);

  late final Listenable isLeaving = Listenable.merge([
    isSigningOut,
    isDeleting,
  ]);

  /// Apple hands out one of these to anyone who hides their email.
  static const String relayDomain = '@privaterelay.appleid.com';

  Future<void> signOut() async {
    final l10n = context.l10n;
    final auth = context.read<AuthCubit>();
    final isSure = await ConfirmSheet.ask(
      context,
      title: l10n.signOutTitle,
      message: l10n.signOutHelp,
      confirmLabel: l10n.signOut,
      losesSomething: false,
    );
    if (!isSure || !mounted) return;
    isSigningOut.value = true;
    await auth.signOut();
    if (mounted) isSigningOut.value = false;
  }

  Future<void> deleteAccount() async {
    final l10n = context.l10n;
    final auth = context.read<AuthCubit>();
    final isSure = await ConfirmSheet.ask(
      context,
      title: l10n.deleteTitle,
      message: l10n.deleteHelp,
      confirmLabel: l10n.deleteAccount,
    );
    if (!isSure || !mounted) return;
    isDeleting.value = true;
    final outcome = await auth.deleteAccount();
    if (!mounted) return;
    isDeleting.value = false;
    // Cut off half way, they are on a page of its own by now.
    if (outcome == AccountDeletion.failed) {
      Notice.problem(
        context,
        l10n.deleteFailed,
        detail: l10n.deleteFailedHelp,
      );
    }
  }

  @override
  void dispose() {
    isSigningOut.dispose();
    isDeleting.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final email = widget.profile.email?.trim() ?? '';
    return ListenableBuilder(
      listenable: isLeaving,
      builder: (context, _) {
        final isBusy = isSigningOut.value || isDeleting.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeading(l10n.groupAccount),
            if (email.isNotEmpty)
              LedgerRow(
                label: l10n.email,
                detail: email.endsWith(relayDomain) ? l10n.emailHidden : email,
                value: l10n.emailPrivate,
                minHeight: 59,
              ),
            LedgerRow(
              label: l10n.legal,
              onTap: () => unawaited(
                AppRoutes.sheet<void>(context, (_) => const LegalSheet()),
              ),
            ),
            LedgerRow(
              label: isSigningOut.value ? l10n.signingOut : l10n.signOut,
              labelColor: isBusy ? theme.ink2 : null,
              trailing: const SizedBox.shrink(),
              onTap: isBusy ? null : () => unawaited(signOut()),
            ),
            LedgerRow(
              label: isDeleting.value ? l10n.deleting : l10n.deleteAccount,
              labelColor: isBusy ? theme.ink2 : theme.red,
              hasRule: false,
              trailing: const SizedBox.shrink(),
              onTap: isBusy ? null : () => unawaited(deleteAccount()),
            ),
          ],
        );
      },
    );
  }
}
