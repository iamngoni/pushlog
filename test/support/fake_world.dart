//
//  pushlog
//  fake_world.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:firebase_auth/firebase_auth.dart';
import 'package:pushlog/auth/models/user_profile.dart';
import 'package:pushlog/auth/services/auth_service.dart';
import 'package:pushlog/auth/services/profile_service.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/core/services/app_info_service.dart';
import 'package:pushlog/core/services/competition_notification_service.dart';
import 'package:pushlog/core/services/pushlog_api_client.dart';
import 'package:pushlog/core/services/reminder_service.dart';
import 'package:pushlog/core/services/storage_service.dart';
import 'package:pushlog/core/state/theme_mode_cubit.dart';
import 'package:pushlog/friends/state/friends_cubit.dart';
import 'package:pushlog/injection.dart';
import 'package:pushlog/live/services/face_tracking_service.dart';
import 'package:pushlog/platform/health/health_service.dart';
import 'package:pushlog/platform/phone/phone_service.dart';
import 'package:pushlog/platform/watch/watch_service.dart';
import 'package:pushlog/settings/services/alert_access.dart';
import 'package:pushlog/weight/models/repos/abs/weight_repository.dart';
import 'package:pushlog/weight/models/repos/impl/cloud_weight_repository.dart';
import 'package:pushlog/weight/models/repos/impl/local_weight_repository.dart';
import 'package:pushlog/weight/state/weight_cubit.dart';
import 'package:pushlog/workout/models/data/workout_snapshot.dart';
import 'package:pushlog/workout/models/repos/abs/workout_repository.dart';
import 'package:pushlog/workout/models/repos/impl/cloud_workout_repository.dart';
import 'package:pushlog/workout/models/repos/impl/local_workout_repository.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'demo.dart';
import 'fake_account.dart';
import 'fake_server.dart';

/// A made-up person and the made-up server their training is on, with the
/// real app put together around them.
class FakeWorld {
  /// Someone who has [training] behind them. Without any they have only just
  /// signed in, and with [isSignedIn] false not even that.
  factory FakeWorld({WorkoutLoaded? training, bool isSignedIn = true}) {
    final person = FakePerson(uid: Demo.me.uid, email: Demo.me.email);
    final world = FakeWorld._(
      server: FakeServer(
        me: training == null
            ? UserProfile(uid: Demo.me.uid, email: Demo.me.email)
            : UserProfile(
                uid: Demo.me.uid,
                email: Demo.me.email,
                username: Demo.me.username,
                usernameLower: Demo.me.usernameLower,
              ),
      ),
      account: person.account = FakeAccount(
        person: person,
        isSignedIn: isSignedIn,
      ),
    );
    if (training != null) {
      world.server.snapshot = WorkoutSnapshot(
        dayTotals: training.dayTotals,
        sessions: training.sessions,
        preferences: training.preferences,
        updatedAt: Demo.now,
      );
    }
    return world;
  }

  FakeWorld._({required this.server, required this.account});

  final FakeServer server;
  final FakeAccount account;

  /// Gives them friends, someone who wants to be one, and a few weigh-ins.
  void befriend() {
    for (final friend in Demo.board().where((friend) => !friend.isMe)) {
      server
        ..people.add(
          UserProfile(
            uid: friend.uid,
            username: friend.username,
            usernameLower: friend.username,
            todayCount: friend.todayCount,
            weekCount: friend.weekCount,
            totalAllTime: friend.totalAllTime,
            bestDay: friend.bestDay,
            streak: friend.streak,
          ),
        )
        ..friends.add(friend.uid)
        ..training[friend.uid] = Demo.maya;
    }
    server
      ..people.add(
        const UserProfile(
          uid: 'tendaim',
          username: 'tendaim',
          usernameLower: 'tendaim',
        ),
      )
      ..incoming.add('tendaim')
      ..weightSettings = Demo.weight().settings
      ..weightBoard.addAll(Demo.weight().board)
      ..weighIns.addAll({
        for (final entry in Demo.weight().entries)
          entry.recordedOn: entry.weightGrams,
      });
  }

  /// Everything `configureInjection` registers, with this server and this
  /// person in place of ours. The phone's own services can be the real ones
  /// or not.
  Future<void> register({
    required AppInfoService info,
    required ReminderService reminders,
    required CompetitionNotificationService alerts,
    required HealthService health,
    required FaceTrackingService camera,
    required WatchService watch,
    required PhoneService phone,
  }) async {
    final storage = StorageService(await SharedPreferences.getInstance());
    final api = PushlogApiClient(auth: account, transport: server.answer);
    final profiles = ProfileService(api, storage: storage);
    String scope() => account.currentUser?.uid ?? 'guest';
    final local = LocalWorkoutRepository(
      storage: storage,
      scopeResolver: scope,
    );

    await getIt.reset();
    getIt
      ..registerSingleton<FirebaseAuth>(account)
      ..registerSingleton<StorageService>(storage)
      ..registerSingleton<ProfileService>(profiles)
      ..registerSingleton<AppInfoService>(info)
      ..registerSingleton<ReminderService>(reminders)
      ..registerSingleton<CompetitionNotificationService>(alerts)
      ..registerSingleton<HealthService>(health)
      ..registerSingleton<FaceTrackingService>(camera)
      ..registerSingleton<WatchService>(watch)
      ..registerSingleton<PhoneService>(phone)
      ..registerSingleton<AlertAccess>(
        AlertAccess(reminders: reminders, phone: phone),
      )
      ..registerSingleton<LocalWorkoutRepository>(local)
      ..registerSingleton<WorkoutRepository>(
        CloudWorkoutRepository(localRepository: local, auth: account, api: api),
      )
      ..registerSingleton<WeightRepository>(
        CloudWeightRepository(
          local: LocalWeightRepository(storage: storage, scopeResolver: scope),
          api: api,
        ),
      )
      ..registerSingleton<ThemeModeCubit>(ThemeModeCubit(storage))
      ..registerFactory<AuthCubit>(
        () => AuthCubit(
          authService: AuthService(account, FakeGoogle()),
          profileService: profiles,
          reminderService: reminders,
          alertService: alerts,
          watchService: watch,
          workoutRepository: getIt<WorkoutRepository>(),
          weightRepository: getIt<WeightRepository>(),
        ),
      )
      ..registerFactory<FriendsCubit>(() => FriendsCubit(profiles))
      ..registerFactory<WeightCubit>(
        () => WeightCubit(getIt<WeightRepository>()),
      )
      ..registerFactory<WorkoutBloc>(
        () => WorkoutBloc(
          repository: getIt<WorkoutRepository>(),
          reminderService: reminders,
        ),
      );
  }
}
