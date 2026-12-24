//
//  pushlog
//  counting_page.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/injection.dart';
import 'package:pushlog/live/models/count_request.dart';
import 'package:pushlog/live/services/face_tracking_service.dart';
import 'package:pushlog/live/state/counting/counting_bloc.dart';
import 'package:pushlog/live/views/widgets/counting_view.dart';
import 'package:pushlog/platform/health/health_service.dart';
import 'package:pushlog/platform/phone/phone_service.dart';
import 'package:pushlog/platform/watch/watch_service.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// One set, from putting the phone down to saving it.
///
/// Closes with the number of reps when it was opened to find a best, and
/// with nothing otherwise.
class CountingPage extends StatelessWidget {
  const CountingPage({required this.request, super.key});

  final CountRequest request;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CountingBloc>(
      create: (context) {
        final workout = context.read<WorkoutBloc>().state;
        return CountingBloc(
          request: request,
          camera: getIt<FaceTrackingService>(),
          watch: getIt<WatchService>(),
          health: getIt<HealthService>(),
          phone: getIt<PhoneService>(),
          usesWatch:
              workout is! WorkoutLoaded || workout.preferences.watchEnabled,
        )..add(const CountingOpened());
      },
      child: CountingView(request: request),
    );
  }
}
