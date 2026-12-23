//
//  pushlog
//  alert_access.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/core/services/reminder_service.dart';
import 'package:pushlog/core/views/widgets/notice.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/platform/phone/phone_service.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// Switches alerts on and off.
///
/// An alert is only shown as on when the phone will really deliver it, so
/// permission comes first and the change is saved after.
class AlertAccess {
  const AlertAccess({
    required ReminderService reminders,
    required PhoneService phone,
  }) : _reminders = reminders,
       _phone = phone;

  final ReminderService _reminders;
  final PhoneService _phone;

  Future<void> change(
    BuildContext context, {
    required bool isOn,
    required WorkoutPreferences Function(WorkoutPreferences now) apply,
  }) async {
    final bloc = context.read<WorkoutBloc>();
    final l10n = context.l10n;
    if (isOn && !await _reminders.requestPermissions()) {
      if (!context.mounted) return;
      Notice.problem(
        context,
        l10n.alertsBlocked,
        detail: l10n.alertsBlockedHelp,
        actionLabel: l10n.openSettings,
        onAction: () => unawaited(_phone.openSettings()),
      );
      return;
    }
    final state = bloc.state;
    if (state is! WorkoutLoaded) return;
    // Built from what is saved now. Permission can take a while to answer,
    // and something else may have changed in the meantime.
    bloc.add(UpdatePreferencesEvent(apply(state.preferences)));
  }
}
