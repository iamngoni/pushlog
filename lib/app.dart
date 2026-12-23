//
//  pushlog
//  app.dart
//
//  Created by Ngonidzashe Mangudya on 2026/04/16.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/app/views/widgets/root_view.dart';
import 'package:pushlog/app/views/widgets/tablet_zoom.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/state/theme_mode_cubit.dart';
import 'package:pushlog/injection.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

class App extends StatelessWidget {
  const App({super.key});

  static final SentryNavigatorObserver navigatorObserver =
      SentryNavigatorObserver();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          lazy: false,
          create: (_) => getIt<AuthCubit>(),
        ),
        BlocProvider<ThemeModeCubit>.value(value: getIt<ThemeModeCubit>()),
      ],
      child: BlocBuilder<ThemeModeCubit, ThemeMode>(
        builder: (context, mode) => MaterialApp(
          onGenerateTitle: (context) => context.l10n.appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light.toMaterialTheme(),
          darkTheme: AppTheme.dark.toMaterialTheme(),
          // Whatever the phone does, until someone picks a side.
          themeMode: mode,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: const [Locale('en')],
          navigatorObservers: [navigatorObserver],
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              // Text grows with the phone's setting, up to a point. The
              // numbers people read from the floor are already larger than
              // any setting asks for, and past this the buttons under them
              // would leave the screen.
              data: media.copyWith(
                textScaler: media.textScaler.clamp(maxScaleFactor: 1.4),
              ),
              child: TabletZoom(child: child ?? const SizedBox.shrink()),
            );
          },
          home: const RootView(),
        ),
      ),
    );
  }
}
