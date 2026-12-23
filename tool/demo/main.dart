//
//  pushlog
//  main.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

// The whole app, on a real phone, with a made-up person in it.
//
//   flutter run --flavor development -t tool/demo/main.dart
//
// On an iPhone the Xcode project picks the file instead. Set FLUTTER_TARGET
// there to this one while you need it.
//
// Their account and the server are made up as well and kept in memory, so
// nothing done here reaches anyone. The camera, the watch, the reminders and
// the health app are the phone's own.
//
// DAY says where their day is: signedOut, new, before, part, done or rest.
// KEEP=true starts with what the last run left on the phone.
import 'package:flutter/widgets.dart';
import 'package:pushlog/app.dart';
import 'package:pushlog/core/services/app_info_service.dart';
import 'package:pushlog/core/services/reminder_service.dart';
import 'package:pushlog/live/services/face_tracking_service.dart';
import 'package:pushlog/platform/health/health_service.dart';
import 'package:pushlog/platform/phone/phone_service.dart';
import 'package:pushlog/platform/watch/watch_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/support/demo.dart';
import '../../test/support/fake_phone.dart';
import '../../test/support/fake_world.dart';

const String day = String.fromEnvironment('DAY', defaultValue: 'part');
const bool isKept = bool.fromEnvironment('KEEP');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!isKept) await (await SharedPreferences.getInstance()).clear();

  final world = FakeWorld(
    training: switch (day) {
      'signedOut' || 'new' => null,
      'before' => Demo.workout(),
      'done' => Demo.workout(todays: Demo.allOfToday),
      'rest' => Demo.workout(days: Demo.otherDays),
      _ => Demo.workout(todays: Demo.partOfToday),
    },
    // ignore: avoid_redundant_argument_values, DAY decides.
    isSignedIn: day != 'signedOut',
  )..befriend();
  final reminders = ReminderService();
  await reminders.initialize();
  await world.register(
    info: const AppInfoService(),
    reminders: reminders,
    alerts: FakeAlerts(),
    health: const HealthService(),
    camera: FaceTrackingService(),
    watch: WatchService(),
    phone: const PhoneService(),
  );
  runApp(const App());
}
