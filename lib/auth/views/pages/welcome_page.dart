//
//  pushlog
//  welcome_page.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/auth/views/widgets/sign_in_panel.dart';
import 'package:pushlog/auth/views/widgets/welcome_photo.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/views/widgets/pushlog_page.dart';

/// What Pushlog does, in one picture, and the way in.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  /// On Android, signing in with Apple is a detour through a web page to an
  /// account that cannot be reached again without the same detour. Google is
  /// already on the phone.
  static bool get offersApple => switch (defaultTargetPlatform) {
    TargetPlatform.iOS || TargetPlatform.macOS => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthCubit>().state;
    final panel = SignInPanel(
      offersApple: offersApple,
      problem: state is AuthSignedOut ? state.message : null,
    );
    // The wall behind the clock is pale whatever the phone is set to.
    final photo = AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.light.overlayStyle,
      child: const WelcomePhoto(),
    );
    return PushlogPage(
      isFullBleed: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > constraints.maxHeight;
          return isWide
              ? Row(
                  children: [
                    Expanded(flex: 6, child: photo),
                    Expanded(
                      flex: 5,
                      child: Center(child: SingleChildScrollView(child: panel)),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: photo),
                    panel,
                  ],
                );
        },
      ),
    );
  }
}
