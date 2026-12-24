//
//  pushlog
//  app_routes.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/core/views/widgets/pushlog_sheet.dart';
import 'package:pushlog/friends/state/friends_cubit.dart';
import 'package:pushlog/weight/state/weight_cubit.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// Opens pages and sheets that need to see the signed-in person's data.
///
/// A pushed page sits beside the tabs in the navigator, not under them, so
/// it cannot find their blocs unless they are handed over.
abstract final class AppRoutes {
  static Future<T?> push<T>(
    BuildContext context,
    WidgetBuilder builder, {
    bool isFullScreen = false,
  }) {
    final share = sharing(context);
    return Navigator.of(context).push<T>(
      MaterialPageRoute<T>(
        fullscreenDialog: isFullScreen,
        builder: (_) => share(Builder(builder: builder)),
      ),
    );
  }

  static Future<T?> sheet<T>(BuildContext context, WidgetBuilder builder) {
    final share = sharing(context);
    return PushlogSheet.show<T>(
      context,
      builder: (_) => share(Builder(builder: builder)),
    );
  }

  /// Closes the page or sheet [context] is in, with anything opened on top
  /// of it.
  ///
  /// For closing after a wait. Someone may have put the page away meanwhile,
  /// and a plain pop would then close the one underneath as well.
  static void close<T>(BuildContext context, [T? result]) {
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    Navigator.of(context)
      ..popUntil((other) => other == route)
      ..pop(result);
  }

  static Widget Function(Widget child) sharing(BuildContext context) {
    final workout = context.read<WorkoutBloc>();
    final friends = context.read<FriendsCubit>();
    final weight = context.read<WeightCubit>();
    return (child) => MultiBlocProvider(
      providers: [
        BlocProvider<WorkoutBloc>.value(value: workout),
        BlocProvider<FriendsCubit>.value(value: friends),
        BlocProvider<WeightCubit>.value(value: weight),
      ],
      child: child,
    );
  }
}
