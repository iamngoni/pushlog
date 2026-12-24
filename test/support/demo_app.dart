//
//  pushlog
//  demo_app.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pushlog/app/views/widgets/tablet_zoom.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/state/theme_mode_cubit.dart';
import 'package:pushlog/friends/state/friends_cubit.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/live/state/counting/counting_bloc.dart';
import 'package:pushlog/weight/state/weight_cubit.dart';
import 'package:pushlog/weight/state/weight_state.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

import 'demo.dart';
import 'mocks.dart';
import 'screen.dart';

/// One page inside the app it belongs to, knowing what its [Screen] says.
///
/// The blocs are stand-ins. Send new states through the controllers, and ask
/// the blocs what the page told them.
class DemoApp {
  DemoApp(this.screen) {
    whenListen(
      auth,
      auths.stream,
      initialState: screen.auth ?? const AuthAuthenticated(Demo.me),
    );
    whenListen(
      workout,
      workouts.stream,
      initialState: (screen.workout ?? Demo.workout)(),
    );
    whenListen(
      friends,
      friendships.stream,
      initialState: (screen.friends ?? Demo.friends)(),
    );
    when(
      () => friends.loadFriendActivity(any()),
    ).thenAnswer((_) async => Demo.maya);
    whenListen(
      weight,
      weights.stream,
      initialState: (screen.weight ?? Demo.weight)(),
    );
    when(weight.loadBoard).thenAnswer((_) async {});
    whenListen(
      theme,
      const Stream<ThemeMode>.empty(),
      initialState: ThemeMode.system,
    );
    whenListen(
      counting,
      counts.stream,
      initialState: screen.counting?.call() ?? const CountingState(),
    );
    when(() => counting.preview).thenReturn(null);
  }

  final Screen screen;

  final MockAuth auth = MockAuth();
  final MockWorkout workout = MockWorkout();
  final MockFriends friends = MockFriends();
  final MockWeight weight = MockWeight();
  final MockTheme theme = MockTheme();
  final MockCounting counting = MockCounting();

  final StreamController<AuthState> auths = StreamController.broadcast();
  final StreamController<WorkoutState> workouts = StreamController.broadcast();
  final StreamController<FriendsState> friendships =
      StreamController.broadcast();
  final StreamController<WeightState> weights = StreamController.broadcast();
  final StreamController<CountingState> counts = StreamController.broadcast();

  Widget widget({GlobalKey? key, bool isDark = false, int? textPercent}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>.value(value: auth),
        BlocProvider<WorkoutBloc>.value(value: workout),
        BlocProvider<FriendsCubit>.value(value: friends),
        BlocProvider<WeightCubit>.value(value: weight),
        BlocProvider<ThemeModeCubit>.value(value: theme),
        BlocProvider<CountingBloc>.value(value: counting),
      ],
      child: RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light.toMaterialTheme(),
          darkTheme: AppTheme.dark.toMaterialTheme(),
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: const [Locale('en')],
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear((textPercent ?? 100) / 100),
            ),
            child: TabletZoom(child: child!),
          ),
          home: screen.page(),
        ),
      ),
    );
  }

  Future<void> close() async {
    await auths.close();
    await workouts.close();
    await friendships.close();
    await weights.close();
    await counts.close();
  }
}
