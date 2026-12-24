//
//  pushlog
//  training_gate.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/app/views/pages/home_page.dart';
import 'package:pushlog/app/views/pages/load_failed_page.dart';
import 'package:pushlog/app/views/pages/loading_page.dart';
import 'package:pushlog/training/views/pages/plan_setup_page.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// Nobody reaches the tabs without a plan to put on them.
class TrainingGate extends StatelessWidget {
  const TrainingGate({required this.uid, super.key});

  final String uid;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkoutBloc, WorkoutState>(
      // The tabs listen for themselves. Rebuilding this on every rep would
      // rebuild all four of them.
      buildWhen: (previous, current) =>
          current is! WorkoutLoaded ||
          previous is! WorkoutLoaded ||
          previous.preferences.hasCompletedOnboarding !=
              current.preferences.hasCompletedOnboarding,
      builder: (context, state) => switch (state) {
        WorkoutInitial() || WorkoutLoading() => const LoadingPage(),
        WorkoutError() => LoadFailedPage(
          onRetry: () =>
              context.read<WorkoutBloc>().add(const LoadWorkoutDataEvent()),
        ),
        WorkoutLoaded() when !state.preferences.hasCompletedOnboarding =>
          const PlanSetupPage(),
        WorkoutLoaded() => HomePage(uid: uid),
      },
    );
  }
}
