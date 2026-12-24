//
//  pushlog
//  fake_phone.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:mocktail/mocktail.dart';
import 'package:pushlog/core/services/competition_notification_service.dart';
import 'package:pushlog/core/services/reminder_service.dart';
import 'package:pushlog/platform/health/health_service.dart';
import 'package:pushlog/platform/phone/phone_service.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';

/// The phone as an object: on the floor, with its screen on or off.
class FakePhone extends Fake implements PhoneService {
  final StreamController<bool> _flatness = StreamController.broadcast();

  bool isKeptAwake = false;
  int timesSettingsOpened = 0;

  void lie({required bool isFlat}) => _flatness.add(isFlat);

  @override
  Stream<bool> get flatness => _flatness.stream;

  @override
  Future<void> keepAwake({required bool isOn}) async => isKeptAwake = isOn;

  @override
  Future<bool> openSettings() async {
    timesSettingsOpened++;
    return true;
  }
}

/// Apple Health or Health Connect.
class FakeHealth extends Fake implements HealthService {
  HealthAuthorizationStatus status = HealthAuthorizationStatus.authorized;

  /// Whether it lets the app write once it is asked.
  bool allows = true;

  /// Reps of each workout written to it, by the id it was given.
  final Map<String, int> workouts = {};

  @override
  Future<HealthAuthorizationStatus> authorizationStatus() async => status;

  @override
  Future<bool> requestAuthorization() async {
    status = allows
        ? HealthAuthorizationStatus.authorized
        : HealthAuthorizationStatus.denied;
    return allows;
  }

  @override
  Future<bool> saveLiveSession({
    required int reps,
    required Duration duration,
    required int manualAdjustments,
    required DateTime endedAt,
    required String externalId,
    int? effortScore,
  }) async {
    if (status != HealthAuthorizationStatus.authorized) return false;
    workouts[externalId] = reps;
    return true;
  }
}

/// The reminders waiting on the phone.
class FakeReminders extends Fake implements ReminderService {
  /// Whether the phone lets the app send any.
  bool allows = true;

  /// What they were last set up from. Null when there are none.
  WorkoutPreferences? following;

  int timesSetUp = 0;

  @override
  Future<bool> requestPermissions() async => allows;

  @override
  Future<void> syncPreferences(
    WorkoutPreferences preferences, {
    Map<String, int> dayTotals = const {},
  }) async {
    timesSetUp++;
    following = preferences.remindersEnabled ? preferences : null;
  }

  @override
  Future<void> cancelAllManaged() async => following = null;
}

/// Alerts sent by the server when the lead changes.
class FakeAlerts extends Fake implements CompetitionNotificationService {
  bool allows = true;
  bool isOn = false;

  @override
  Future<bool> syncForUser({
    required String uid,
    required bool enabled,
    bool requestPermission = false,
  }) async {
    isOn = enabled && allows;
    return isOn || !enabled;
  }
}
