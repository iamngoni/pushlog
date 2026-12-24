//
//  pushlog
//  workout_preferences.dart
//
//  Created by Ngonidzashe Mangudya on 2026/04/16.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//

import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:pushlog/core/utils/moments.dart';
import 'package:pushlog/training/models/training_plan.dart';

enum LiveDevicePreference { iphoneOnly, iphoneAndWatch }

class WorkoutPreferences extends Equatable {
  const WorkoutPreferences({
    this.remindersEnabled = false,
    this.reminderHour = 19,
    this.reminderMinute = 0,
    this.smartReminderCopyEnabled = true,
    this.streakRemindersEnabled = false,
    this.comebackRemindersEnabled = false,
    this.competitionNotificationsEnabled = true,
    this.healthSyncEnabled = false,
    this.liveDevicePreference = LiveDevicePreference.iphoneOnly,
    this.watchEnabled = true,
    this.trainingPlan,
    this.changedAt = const {},
  });

  /// Everything as it is for someone new, chosen [at] this moment.
  factory WorkoutPreferences.startingOver({required DateTime at}) =>
      WorkoutPreferences(
        changedAt: {for (final name in names) name: at.toUtc()},
      );

  factory WorkoutPreferences.fromJson(
    Map<String, dynamic> json,
  ) => WorkoutPreferences(
    remindersEnabled: (json['remindersEnabled'] as bool?) ?? false,
    reminderHour: (json['reminderHour'] as int?) ?? 19,
    reminderMinute: (json['reminderMinute'] as int?) ?? 0,
    smartReminderCopyEnabled:
        (json['smartReminderCopyEnabled'] as bool?) ?? true,
    streakRemindersEnabled: (json['streakRemindersEnabled'] as bool?) ?? false,
    comebackRemindersEnabled:
        (json['comebackRemindersEnabled'] as bool?) ?? false,
    competitionNotificationsEnabled:
        (json['competitionNotificationsEnabled'] as bool?) ?? true,
    healthSyncEnabled: (json['healthSyncEnabled'] as bool?) ?? false,
    liveDevicePreference: LiveDevicePreference.values.firstWhere(
      (value) => value.name == json['liveDevicePreference'],
      orElse: () => LiveDevicePreference.iphoneOnly,
    ),
    watchEnabled: (json['watchEnabled'] as bool?) ?? true,
    trainingPlan: json['trainingPlan'] == null
        ? null
        : TrainingPlan.fromJson(
            Map<String, dynamic>.from(json['trainingPlan'] as Map),
          ),
    changedAt: {
      for (final MapEntry(:key, :value)
          in (json['changedAt'] as Map<String, dynamic>? ?? const {}).entries)
        key: ?DateTime.tryParse('$value'),
    },
  );

  final bool remindersEnabled;
  final int reminderHour;
  final int reminderMinute;
  final bool smartReminderCopyEnabled;
  final bool streakRemindersEnabled;
  final bool comebackRemindersEnabled;
  final bool competitionNotificationsEnabled;
  final bool healthSyncEnabled;

  /// Versions before 1.3.0 asked for this before every session. Kept so that
  /// a phone still on one of them does not lose its choice.
  final LiveDevicePreference liveDevicePreference;

  /// Whether a paired watch with Pushlog on it joins in during a set.
  final bool watchEnabled;
  final TrainingPlan? trainingPlan;

  /// When each of these was last changed, by the name it is stored under.
  /// One that is not in here has not been changed since before 1.3.0.
  ///
  /// Settings are saved along with every set, so when a phone last saved says
  /// nothing about how old its settings are. This does, and for each of them:
  /// moving a reminder on one phone leaves a plan made on another alone.
  final Map<String, DateTime> changedAt;

  /// What everything here is stored under.
  static const List<String> names = [
    'remindersEnabled',
    ...reminderTime,
    'smartReminderCopyEnabled',
    'streakRemindersEnabled',
    'comebackRemindersEnabled',
    'competitionNotificationsEnabled',
    'healthSyncEnabled',
    'liveDevicePreference',
    'watchEnabled',
    'trainingPlan',
  ];

  /// Two halves of one choice.
  static const List<String> reminderTime = ['reminderHour', 'reminderMinute'];

  bool get hasCompletedOnboarding => trainingPlan != null;
  bool get remoteNotificationsEnabled =>
      remindersEnabled ||
      competitionNotificationsEnabled ||
      streakRemindersEnabled ||
      comebackRemindersEnabled;

  /// These settings, chosen in place of [last]. Whatever is different was
  /// changed [at] this moment, and the rest when it was before.
  WorkoutPreferences chosenOver(
    WorkoutPreferences last, {
    required DateTime at,
  }) {
    final before = last.toJson();
    final after = toJson();
    final changed = {
      for (final name in names)
        if (jsonEncode(before[name]) != jsonEncode(after[name])) name,
    };
    if (changed.any(reminderTime.contains)) changed.addAll(reminderTime);
    return copyWith(
      changedAt: {
        ...last.changedAt,
        for (final name in changed)
          name: momentAfter(last.changedAt[name], at: at.toUtc()),
      },
    );
  }

  /// The later choice of each, from these and [other].
  ///
  /// Versions before 1.3.0 do not say when they changed one. Without a time on
  /// either it is the one from the [isLaterSave].
  WorkoutPreferences mergeWith(
    WorkoutPreferences other, {
    required bool isLaterSave,
  }) {
    final mine = toJson();
    final theirs = other.toJson();
    final kept = <String, dynamic>{};
    final times = <String, DateTime>{};
    for (final name in names) {
      final isMine =
          isLater(changedAt[name], other.changedAt[name]) ?? isLaterSave;
      kept[name] = (isMine ? mine : theirs)[name];
      final at = (isMine ? this : other).changedAt[name];
      if (at != null) times[name] = at;
    }
    return WorkoutPreferences.fromJson(kept).copyWith(changedAt: times);
  }

  Map<String, dynamic> toJson() => {
    'remindersEnabled': remindersEnabled,
    'reminderHour': reminderHour,
    'reminderMinute': reminderMinute,
    'smartReminderCopyEnabled': smartReminderCopyEnabled,
    'streakRemindersEnabled': streakRemindersEnabled,
    'comebackRemindersEnabled': comebackRemindersEnabled,
    'competitionNotificationsEnabled': competitionNotificationsEnabled,
    'healthSyncEnabled': healthSyncEnabled,
    'liveDevicePreference': liveDevicePreference.name,
    // Left out until it is switched off.
    if (!watchEnabled) 'watchEnabled': false,
    'trainingPlan': trainingPlan?.toJson(),
    if (changedAt.isNotEmpty)
      'changedAt': {
        for (final MapEntry(key: name, value: at) in changedAt.entries)
          name: at.toUtc().toIso8601String(),
      },
  };

  WorkoutPreferences copyWith({
    bool? remindersEnabled,
    int? reminderHour,
    int? reminderMinute,
    bool? smartReminderCopyEnabled,
    bool? streakRemindersEnabled,
    bool? comebackRemindersEnabled,
    bool? competitionNotificationsEnabled,
    bool? healthSyncEnabled,
    LiveDevicePreference? liveDevicePreference,
    bool? watchEnabled,
    TrainingPlan? Function()? trainingPlan,
    Map<String, DateTime>? changedAt,
  }) => WorkoutPreferences(
    remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    reminderHour: reminderHour ?? this.reminderHour,
    reminderMinute: reminderMinute ?? this.reminderMinute,
    smartReminderCopyEnabled:
        smartReminderCopyEnabled ?? this.smartReminderCopyEnabled,
    streakRemindersEnabled:
        streakRemindersEnabled ?? this.streakRemindersEnabled,
    comebackRemindersEnabled:
        comebackRemindersEnabled ?? this.comebackRemindersEnabled,
    competitionNotificationsEnabled:
        competitionNotificationsEnabled ?? this.competitionNotificationsEnabled,
    healthSyncEnabled: healthSyncEnabled ?? this.healthSyncEnabled,
    liveDevicePreference: liveDevicePreference ?? this.liveDevicePreference,
    watchEnabled: watchEnabled ?? this.watchEnabled,
    trainingPlan: trainingPlan == null ? this.trainingPlan : trainingPlan(),
    changedAt: changedAt ?? this.changedAt,
  );

  @override
  List<Object?> get props => [
    remindersEnabled,
    reminderHour,
    reminderMinute,
    smartReminderCopyEnabled,
    streakRemindersEnabled,
    comebackRemindersEnabled,
    competitionNotificationsEnabled,
    healthSyncEnabled,
    liveDevicePreference,
    watchEnabled,
    trainingPlan,
    changedAt,
  ];
}
