//
//  pushlog
//  injection.dart
//
//  Created by Ngonidzashe Mangudya on 2026/04/16.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:pushlog/auth/services/auth_service.dart';
import 'package:pushlog/auth/services/profile_service.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/core/configs/app_environment.dart';
import 'package:pushlog/core/services/app_info_service.dart';
import 'package:pushlog/core/services/competition_notification_service.dart';
import 'package:pushlog/core/services/pushlog_api_client.dart';
import 'package:pushlog/core/services/reminder_service.dart';
import 'package:pushlog/core/services/storage_service.dart';
import 'package:pushlog/core/state/theme_mode_cubit.dart';
import 'package:pushlog/friends/state/friends_cubit.dart';
import 'package:pushlog/live/services/face_tracking_service.dart';
import 'package:pushlog/platform/health/health_service.dart';
import 'package:pushlog/platform/phone/phone_service.dart';
import 'package:pushlog/platform/watch/watch_service.dart';
import 'package:pushlog/settings/services/alert_access.dart';
import 'package:pushlog/weight/models/repos/abs/weight_repository.dart';
import 'package:pushlog/weight/models/repos/impl/cloud_weight_repository.dart';
import 'package:pushlog/weight/models/repos/impl/local_weight_repository.dart';
import 'package:pushlog/weight/state/weight_cubit.dart';
import 'package:pushlog/workout/models/repos/abs/workout_repository.dart';
import 'package:pushlog/workout/models/repos/impl/cloud_workout_repository.dart';
import 'package:pushlog/workout/models/repos/impl/local_workout_repository.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GetIt getIt = GetIt.instance;

Future<void> configureInjection({required AppEnvironment environment}) async {
  if (getIt.isRegistered<SharedPreferences>()) {
    await getIt.reset();
  }

  final prefs = await SharedPreferences.getInstance();
  final firebaseAuth = FirebaseAuth.instance;
  final googleSignIn = GoogleSignIn.instance;
  final api = PushlogApiClient(
    auth: firebaseAuth,
    baseUrl: apiBaseUrlFor(environment),
  );
  final reminderService = ReminderService();
  await reminderService.initialize();
  final competitionNotificationService = CompetitionNotificationService(
    api: api,
  );
  await competitionNotificationService.initialize();
  final storageService = StorageService(prefs);
  final localRepository = LocalWorkoutRepository(
    storage: storageService,
    scopeResolver: () => firebaseAuth.currentUser?.uid ?? 'guest',
  );
  final profileService = ProfileService(api, storage: storageService);
  const appInfoService = AppInfoService();
  const healthService = HealthService();
  final faceTrackingService = FaceTrackingService();
  final watchService = WatchService();
  const phoneService = PhoneService();
  final authService = AuthService(
    firebaseAuth,
    googleSignIn,
  );
  final workoutRepo = CloudWorkoutRepository(
    localRepository: localRepository,
    auth: firebaseAuth,
    api: api,
  );
  final localWeightRepository = LocalWeightRepository(
    storage: storageService,
    scopeResolver: () => firebaseAuth.currentUser?.uid ?? 'guest',
  );
  final weightRepo = CloudWeightRepository(
    local: localWeightRepository,
    api: api,
  );

  getIt
    ..registerSingleton<SharedPreferences>(prefs)
    ..registerSingleton<FirebaseAuth>(firebaseAuth)
    ..registerSingleton<GoogleSignIn>(googleSignIn)
    ..registerSingleton<PushlogApiClient>(api)
    ..registerSingleton<ReminderService>(reminderService)
    ..registerSingleton<CompetitionNotificationService>(
      competitionNotificationService,
    )
    ..registerSingleton<StorageService>(storageService)
    ..registerSingleton<AppInfoService>(appInfoService)
    ..registerSingleton<AuthService>(authService)
    ..registerSingleton<ProfileService>(profileService)
    ..registerSingleton<HealthService>(healthService)
    ..registerSingleton<FaceTrackingService>(faceTrackingService)
    ..registerSingleton<WatchService>(watchService)
    ..registerSingleton<PhoneService>(phoneService)
    ..registerSingleton<AlertAccess>(
      AlertAccess(reminders: reminderService, phone: phoneService),
    )
    ..registerSingleton<LocalWorkoutRepository>(
      localRepository,
    )
    ..registerSingleton<WorkoutRepository>(workoutRepo)
    ..registerSingleton<WeightRepository>(weightRepo)
    ..registerFactory<WeightCubit>(
      () => WeightCubit(getIt<WeightRepository>()),
    )
    ..registerFactory<AuthCubit>(
      () => AuthCubit(
        authService: getIt<AuthService>(),
        profileService: getIt<ProfileService>(),
        reminderService: getIt<ReminderService>(),
        alertService: getIt<CompetitionNotificationService>(),
        watchService: getIt<WatchService>(),
        workoutRepository: getIt<WorkoutRepository>(),
        weightRepository: getIt<WeightRepository>(),
      ),
    )
    // One for the whole app. The choice has to outlive any one screen.
    ..registerSingleton<ThemeModeCubit>(ThemeModeCubit(storageService))
    ..registerFactory<FriendsCubit>(
      () => FriendsCubit(getIt<ProfileService>()),
    )
    ..registerFactory<WorkoutBloc>(
      () => WorkoutBloc(
        repository: getIt<WorkoutRepository>(),
        reminderService: getIt<ReminderService>(),
      ),
    );
}
