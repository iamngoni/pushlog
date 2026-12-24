//
//  pushlog
//  root_view.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/app/views/pages/loading_page.dart';
import 'package:pushlog/app/views/widgets/signed_in_root.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/auth/views/pages/account_blocked_page.dart';
import 'package:pushlog/auth/views/pages/account_deleted_page.dart';
import 'package:pushlog/auth/views/pages/username_page.dart';
import 'package:pushlog/auth/views/pages/welcome_page.dart';

/// Decides what someone sees first, from whether they are signed in.
class RootView extends StatelessWidget {
  const RootView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      // Whatever was open belonged to the person who has just left.
      listenWhen: (previous, current) =>
          previous is AuthAuthenticated && current is! AuthAuthenticated,
      listener: (context, _) =>
          Navigator.of(context).popUntil((route) => route.isFirst),
      builder: (context, state) => switch (state) {
        AuthLoading() => const LoadingPage(),
        AuthSignedOut() => const WelcomePage(),
        AuthBlocked() => AccountBlockedPage(message: state.message),
        AuthDeleted() => const AccountDeletedPage(),
        AuthNeedsUsername() => UsernamePage(state: state),
        AuthAuthenticated() => SignedInRoot(
          // A different account starts from nothing.
          key: ValueKey(state.profile.uid),
          profile: state.profile,
        ),
      },
    );
  }
}
