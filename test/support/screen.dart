//
//  pushlog
//  screen.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/friends/state/friends_cubit.dart';
import 'package:pushlog/live/state/counting/counting_bloc.dart';
import 'package:pushlog/weight/state/weight_state.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

typedef Act = Future<void> Function(WidgetTester tester);

/// One page to draw, and what the app knows while it is open.
class Screen {
  const Screen(
    this.name,
    this.page, {
    this.workout,
    this.friends,
    this.weight,
    this.counting,
    this.auth,
    this.then,
  });

  final String name;
  final Widget Function() page;
  final WorkoutLoaded Function()? workout;
  final FriendsState Function()? friends;
  final WeightState Function()? weight;
  final CountingState Function()? counting;
  final AuthState? auth;

  /// Taps and drags to make before the picture is taken.
  final Act? then;
}
