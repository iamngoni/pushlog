//
//  pushlog
//  signed_in_root.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/app/views/widgets/training_gate.dart';
import 'package:pushlog/auth/models/user_profile.dart';
import 'package:pushlog/friends/state/friends_cubit.dart';
import 'package:pushlog/injection.dart';
import 'package:pushlog/weight/state/weight_cubit.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// Loads one person's training, friends and weight, and keeps them for as
/// long as that person is signed in.
class SignedInRoot extends StatelessWidget {
  const SignedInRoot({required this.profile, super.key});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<WorkoutBloc>(
          create: (_) =>
              getIt<WorkoutBloc>()..add(const LoadWorkoutDataEvent()),
        ),
        BlocProvider<FriendsCubit>(
          create: (_) {
            final cubit = getIt<FriendsCubit>();
            unawaited(cubit.load(me: profile, todayCount: profile.todayCount));
            return cubit;
          },
        ),
        BlocProvider<WeightCubit>(
          // Not when a page first asks for it. A weigh-in from somewhere
          // without signal is waiting to go up.
          lazy: false,
          create: (_) {
            final cubit = getIt<WeightCubit>();
            unawaited(cubit.load());
            return cubit;
          },
        ),
      ],
      child: TrainingGate(uid: profile.uid),
    );
  }
}
