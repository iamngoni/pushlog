//
//  pushlog
//  home_page.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/core/configs/app_haptics.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/services/competition_notification_service.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/core/views/widgets/app_theme_scope.dart';
import 'package:pushlog/core/views/widgets/pushlog_page.dart';
import 'package:pushlog/core/views/widgets/pushlog_tab.dart';
import 'package:pushlog/core/views/widgets/pushlog_tab_bar.dart';
import 'package:pushlog/friends/state/friends_cubit.dart';
import 'package:pushlog/friends/views/pages/friends_page.dart';
import 'package:pushlog/history/views/pages/history_page.dart';
import 'package:pushlog/injection.dart';
import 'package:pushlog/platform/watch/watch_link.dart';
import 'package:pushlog/platform/watch/watch_service.dart';
import 'package:pushlog/settings/views/pages/you_page.dart';
import 'package:pushlog/today/models/day_outlook.dart';
import 'package:pushlog/today/models/day_stage.dart';
import 'package:pushlog/today/views/pages/today_page.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// The four tabs.
class HomePage extends StatefulWidget {
  const HomePage({required this.uid, super.key});

  /// Whose training this is.
  final String uid;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  final ValueNotifier<PushlogTab> tab = ValueNotifier(PushlogTab.today);
  final ValueNotifier<DateTime> day = ValueNotifier(dateOnly(DateTime.now()));

  /// Tabs opened so far. A tab is built when it is first opened, then kept,
  /// so History stays on the month it was left on.
  final Set<PushlogTab> opened = {PushlogTab.today};

  late final WatchLink watch;
  Timer? midnight;
  DateTime friendsLoadedAt = DateTime.now();

  static const Duration friendsStayFresh = Duration(seconds: 45);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    watch = WatchLink(
      watch: getIt<WatchService>(),
      workout: context.read<WorkoutBloc>(),
      owner: widget.uid,
    )..open();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(syncNotifications());
    });
    waitForMidnight();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    midnight?.cancel();
    unawaited(watch.close());
    tab.dispose();
    day.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    startDay();
    unawaited(syncNotifications());
    refreshFriends();
  }

  void startDay() {
    day.value = dateOnly(DateTime.now());
    watch.catchUp();
    waitForMidnight();
  }

  /// Turns the page to the new day for anyone still up, or for a phone left
  /// open on the floor.
  void waitForMidnight() {
    midnight?.cancel();
    final now = DateTime.now();
    midnight = Timer(
      addDays(now, 1).difference(now) + const Duration(seconds: 1),
      startDay,
    );
  }

  void open(PushlogTab next) {
    if (next == tab.value) return;
    AppHaptics.tap();
    opened.add(next);
    tab.value = next;
    if (next == PushlogTab.today || next == PushlogTab.friends) {
      refreshFriends();
    }
  }

  void refreshFriends() {
    final now = DateTime.now();
    if (now.difference(friendsLoadedAt) < friendsStayFresh) return;
    final auth = context.read<AuthCubit>().state;
    final workout = context.read<WorkoutBloc>().state;
    if (auth is! AuthAuthenticated || workout is! WorkoutLoaded) return;
    friendsLoadedAt = now;
    unawaited(
      context.read<FriendsCubit>().load(
        me: auth.profile,
        todayCount: workout.todayCount,
        weekCount: workout.weekCount,
        totalAllTime: workout.totalAllTime,
      ),
    );
  }

  Future<void> syncNotifications() async {
    final auth = context.read<AuthCubit>().state;
    final workout = context.read<WorkoutBloc>().state;
    if (auth is! AuthAuthenticated || workout is! WorkoutLoaded) return;
    await getIt<CompetitionNotificationService>().syncForUser(
      uid: auth.profile.uid,
      enabled: workout.preferences.remoteNotificationsEnabled,
      requestPermission: true,
    );
  }

  Widget pageFor(PushlogTab tab, DateTime day) => switch (tab) {
    PushlogTab.today => TodayPage(day: day, onOpenTab: open),
    PushlogTab.history => HistoryPage(day: day),
    PushlogTab.friends => FriendsPage(day: day),
    PushlogTab.you => YouPage(day: day),
  };

  @override
  Widget build(BuildContext context) {
    final phone = AppTheme.ofPhone(context);
    return BlocListener<WorkoutBloc, WorkoutState>(
      listenWhen: (previous, current) {
        if (previous is! WorkoutLoaded || current is! WorkoutLoaded) {
          return current is WorkoutLoaded;
        }
        return previous.preferences.remoteNotificationsEnabled !=
            current.preferences.remoteNotificationsEnabled;
      },
      listener: (_, _) => unawaited(syncNotifications()),
      child: ValueListenableBuilder<DateTime>(
        valueListenable: day,
        builder: (context, date, _) => ValueListenableBuilder<PushlogTab>(
          valueListenable: tab,
          builder: (context, selected, _) =>
              BlocSelector<WorkoutBloc, WorkoutState, bool>(
                selector: (state) =>
                    state is WorkoutLoaded &&
                    DayOutlook.of(state, date).stage == DayStage.done,
                builder: (context, isDone) {
                  final today = isDone ? AppTheme.finished : phone;
                  return AppThemeScope(
                    theme: selected == PushlogTab.today ? today : phone,
                    child: PushlogPage(
                      bottom: PushlogTabBar(
                        selected: selected,
                        onSelected: open,
                      ),
                      child: IndexedStack(
                        index: selected.index,
                        sizing: StackFit.expand,
                        children: [
                          for (final tab in PushlogTab.values)
                            AppThemeScope(
                              theme: tab == PushlogTab.today ? today : phone,
                              child: opened.contains(tab)
                                  ? pageFor(tab, date)
                                  : const SizedBox.shrink(),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
        ),
      ),
    );
  }
}
