//
//  pushlog
//  devices_group.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/app/app_routes.dart';
import 'package:pushlog/core/state/theme_mode_cubit.dart';
import 'package:pushlog/core/views/widgets/choice_sheet.dart';
import 'package:pushlog/core/views/widgets/ledger_row.dart';
import 'package:pushlog/core/views/widgets/notice.dart';
import 'package:pushlog/core/views/widgets/section_heading.dart';
import 'package:pushlog/injection.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/platform/health/health_app.dart';
import 'package:pushlog/platform/health/health_service.dart';
import 'package:pushlog/platform/watch/watch_service.dart';
import 'package:pushlog/platform/watch/watch_state.dart';
import 'package:pushlog/settings/views/widgets/switch_row.dart';
import 'package:pushlog/weight/models/weight_math.dart';
import 'package:pushlog/weight/state/weight_cubit.dart';
import 'package:pushlog/weight/views/pages/weight_page.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// Weight, and what else on this phone or wrist Pushlog works with.
class DevicesGroup extends StatefulWidget {
  const DevicesGroup({required this.preferences, super.key});

  final WorkoutPreferences preferences;

  @override
  State<DevicesGroup> createState() => _DevicesGroupState();
}

class _DevicesGroupState extends State<DevicesGroup>
    with WidgetsBindingObserver {
  /// Null until the phone has answered.
  final ValueNotifier<HealthAuthorizationStatus?> health = ValueNotifier(null);
  final ValueNotifier<WatchStatus?> watch = ValueNotifier(null);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(look());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Both are changed outside the app: in Settings, or on the watch.
    if (state == AppLifecycleState.resumed) unawaited(look());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    health.dispose();
    watch.dispose();
    super.dispose();
  }

  Future<void> look() async {
    final (allowed, paired) = await (
      getIt<HealthService>().authorizationStatus(),
      getIt<WatchService>().status(),
    ).wait;
    if (!mounted) return;
    health.value = allowed;
    watch.value = paired;
  }

  void save(WorkoutPreferences Function(WorkoutPreferences now) apply) {
    final bloc = context.read<WorkoutBloc>();
    final state = bloc.state;
    if (state is! WorkoutLoaded) return;
    bloc.add(UpdatePreferencesEvent(apply(state.preferences)));
  }

  Future<void> switchHealth({required bool isOn}) async {
    if (isOn) {
      final isAllowed = await getIt<HealthService>().requestAuthorization();
      await look();
      if (!mounted) return;
      if (!isAllowed) {
        final l10n = context.l10n;
        final app = healthAppName(l10n);
        Notice.problem(
          context,
          l10n.healthRefused(app),
          detail: l10n.healthRefusedHelp(app),
        );
        return;
      }
    }
    save((now) => now.copyWith(healthSyncEnabled: isOn));
  }

  Future<void> switchWatch({required bool isOn}) async =>
      save((now) => now.copyWith(watchEnabled: isOn));

  Future<void> pickAppearance() async {
    final l10n = context.l10n;
    final themes = context.read<ThemeModeCubit>();
    final mode = await ChoiceSheet.ask<ThemeMode>(
      context,
      title: l10n.appearance,
      chosen: themes.state,
      options: [
        for (final mode in ThemeMode.values)
          (value: mode, label: nameOf(mode, l10n), detail: null),
      ],
    );
    if (mode != null) await themes.set(mode);
  }

  static String nameOf(ThemeMode mode, AppLocalizations l10n) => switch (mode) {
    ThemeMode.system => l10n.appearancePhone,
    ThemeMode.light => l10n.appearanceLight,
    ThemeMode.dark => l10n.appearanceDark,
  };

  Widget buildHealth(HealthAuthorizationStatus? status) {
    final l10n = context.l10n;
    final app = healthAppName(l10n);
    final isMissing = status == HealthAuthorizationStatus.unavailable;
    // The setting comes along to a new phone, and the permission does not.
    final isAllowed =
        status == null || status == HealthAuthorizationStatus.authorized;
    final isWanted = widget.preferences.healthSyncEnabled;
    return SwitchRow(
      label: app,
      detail: isMissing
          ? l10n.healthMissing
          : isWanted && !isAllowed
          ? l10n.healthDenied(app)
          : Theme.of(context).platform == TargetPlatform.android
          ? l10n.healthAndroid
          : l10n.healthApple,
      isOn: isWanted && isAllowed,
      onChanged: isMissing ? null : switchHealth,
    );
  }

  Widget buildWatch(WatchStatus? status) {
    final l10n = context.l10n;
    final isAndroid = Theme.of(context).platform == TargetPlatform.android;
    final isReady = status?.canUseForWorkout ?? false;
    return SwitchRow(
      label: isAndroid ? l10n.watchWear : l10n.watchApple,
      detail: isReady
          ? l10n.watchReady
          : status == null || !status.isSupported || !status.isPaired
          ? l10n.watchNone
          : isAndroid
          ? l10n.watchInstallWear
          : l10n.watchInstallApple,
      isOn: widget.preferences.watchEnabled,
      onChanged: isReady ? switchWatch : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final weight = context.watch<WeightCubit>().state;
    final latest = weight.entries.lastOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(l10n.groupDevices),
        LedgerRow(
          label: l10n.weight,
          value: latest == null
              ? l10n.weightNotLogged
              : formatWeight(latest.weightGrams, weight.settings.unit),
          onTap: () => unawaited(
            AppRoutes.push<void>(context, (_) => const WeightPage()),
          ),
        ),
        ValueListenableBuilder<HealthAuthorizationStatus?>(
          valueListenable: health,
          builder: (_, status, _) => buildHealth(status),
        ),
        ValueListenableBuilder<WatchStatus?>(
          valueListenable: watch,
          builder: (_, status, _) => buildWatch(status),
        ),
        LedgerRow(
          label: l10n.appearance,
          value: nameOf(context.watch<ThemeModeCubit>().state, l10n),
          hasRule: false,
          onTap: () => unawaited(pickAppearance()),
        ),
      ],
    );
  }
}
