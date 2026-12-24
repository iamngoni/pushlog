//
//  pushlog
//  demo_services.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:dartz/dartz.dart' show Right;
import 'package:mocktail/mocktail.dart';
import 'package:pushlog/core/services/app_info_service.dart';
import 'package:pushlog/core/services/competition_notification_service.dart';
import 'package:pushlog/core/services/reminder_service.dart';
import 'package:pushlog/injection.dart';
import 'package:pushlog/platform/health/health_service.dart';
import 'package:pushlog/platform/phone/phone_service.dart';
import 'package:pushlog/platform/watch/watch_service.dart';
import 'package:pushlog/platform/watch/watch_state.dart';
import 'package:pushlog/platform/watch/watch_today.dart';
import 'package:pushlog/settings/services/alert_access.dart';

import 'mocks.dart';

/// Puts a stand-in behind every service a page reaches for: a phone with a
/// watch, health access and alerts turned on.
Future<void> prepareServices() async {
  registerFallbackValue(Uri());
  registerFallbackValue(const WatchToday(owner: '', day: '', reps: 0));

  final alerts = MockAlerts();
  when(
    () => alerts.syncForUser(
      uid: any(named: 'uid'),
      enabled: any(named: 'enabled'),
      requestPermission: any(named: 'requestPermission'),
    ),
  ).thenAnswer((_) async => true);
  final health = MockHealth();
  when(
    health.authorizationStatus,
  ).thenAnswer((_) async => HealthAuthorizationStatus.authorized);
  final watch = MockWatch();
  when(watch.status).thenAnswer(
    (_) async => const WatchStatus(
      isSupported: true,
      isPaired: true,
      isAppInstalled: true,
      isReachable: true,
      statusLabel: '',
    ),
  );
  when(watch.statuses).thenAnswer((_) => const Stream.empty());
  when(watch.waitingEntries).thenAnswer((_) async => const []);
  when(() => watch.showToday(any())).thenAnswer((_) async {});
  final info = MockAppInfo();
  when(info.load).thenAnswer(
    (_) async => const Right(AppInfo(version: '1.3.0', buildNumber: '28')),
  );

  final reminders = MockReminders();
  const phone = PhoneService();

  await getIt.reset();
  getIt
    ..registerSingleton<CompetitionNotificationService>(alerts)
    ..registerSingleton<ReminderService>(reminders)
    ..registerSingleton<HealthService>(health)
    ..registerSingleton<WatchService>(watch)
    ..registerSingleton<PhoneService>(phone)
    ..registerSingleton<AlertAccess>(
      AlertAccess(reminders: reminders, phone: phone),
    )
    ..registerSingleton<AppInfoService>(info);
}
