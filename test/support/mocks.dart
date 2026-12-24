//
//  pushlog
//  mocks.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/core/services/app_info_service.dart';
import 'package:pushlog/core/services/competition_notification_service.dart';
import 'package:pushlog/core/services/reminder_service.dart';
import 'package:pushlog/core/state/theme_mode_cubit.dart';
import 'package:pushlog/friends/state/friends_cubit.dart';
import 'package:pushlog/live/state/counting/counting_bloc.dart';
import 'package:pushlog/platform/health/health_service.dart';
import 'package:pushlog/platform/watch/watch_service.dart';
import 'package:pushlog/weight/state/weight_cubit.dart';
import 'package:pushlog/weight/state/weight_state.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

class MockAuth extends MockCubit<AuthState> implements AuthCubit {}

class MockWorkout extends MockBloc<WorkoutEvent, WorkoutState>
    implements WorkoutBloc {}

class MockFriends extends MockCubit<FriendsState> implements FriendsCubit {}

class MockWeight extends MockCubit<WeightState> implements WeightCubit {}

class MockTheme extends MockCubit<ThemeMode> implements ThemeModeCubit {}

class MockCounting extends MockBloc<CountingEvent, CountingState>
    implements CountingBloc {}

class MockAlerts extends Mock implements CompetitionNotificationService {}

class MockReminders extends Mock implements ReminderService {}

class MockHealth extends Mock implements HealthService {}

class MockWatch extends Mock implements WatchService {}

class MockAppInfo extends Mock implements AppInfoService {}
