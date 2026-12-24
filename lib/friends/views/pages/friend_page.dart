//
//  pushlog
//  friend_page.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/app/app_routes.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/core/views/widgets/button_size.dart';
import 'package:pushlog/core/views/widgets/button_tone.dart';
import 'package:pushlog/core/views/widgets/choice_sheet.dart';
import 'package:pushlog/core/views/widgets/loading_marks.dart';
import 'package:pushlog/core/views/widgets/page_body.dart';
import 'package:pushlog/core/views/widgets/page_header.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/core/views/widgets/pushlog_page.dart';
import 'package:pushlog/core/views/widgets/section_heading.dart';
import 'package:pushlog/core/views/widgets/square_button.dart';
import 'package:pushlog/core/views/widgets/whole_words.dart';
import 'package:pushlog/friends/models/friend_activity.dart';
import 'package:pushlog/friends/models/friend_profile.dart';
import 'package:pushlog/friends/models/week_duel.dart';
import 'package:pushlog/friends/state/friends_cubit.dart';
import 'package:pushlog/friends/views/widgets/duel_days.dart';
import 'package:pushlog/friends/views/widgets/duel_words.dart';
import 'package:pushlog/friends/views/widgets/friend_actions.dart';
import 'package:pushlog/friends/views/widgets/friend_day_sheet.dart';
import 'package:pushlog/friends/views/widgets/friend_heading.dart';
import 'package:pushlog/friends/views/widgets/friend_session_row.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/workout/models/data/day_log.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// A friend, this week against you, and what they have been doing.
class FriendPage extends StatefulWidget {
  const FriendPage({required this.friend, super.key});

  final FriendProfile friend;

  @override
  State<FriendPage> createState() => _FriendPageState();
}

class _FriendPageState extends State<FriendPage> {
  late final ValueNotifier<Future<FriendActivity>> activity = ValueNotifier(
    load(),
  );
  final ValueNotifier<int> daysShown = ValueNotifier(firstDays);

  static const int firstDays = 7;

  Future<FriendActivity> load() =>
      context.read<FriendsCubit>().loadFriendActivity(widget.friend.uid);

  /// The same two things as on the page for adding friends, from here.
  Future<void> more() async {
    final l10n = context.l10n;
    final friend = widget.friend;
    final isReport = await ChoiceSheet.ask<bool>(
      context,
      title: friend.label,
      chosen: null,
      options: [
        (value: false, label: l10n.remove, detail: l10n.friendRemoveDetail),
        (
          value: true,
          label: l10n.reportAction,
          detail: l10n.friendReportDetail,
        ),
      ],
    );
    if (isReport == null || !mounted) return;
    final act = FriendActions(context);
    final isDone = isReport
        ? await act.report(uid: friend.uid, name: friend.label)
        : await act.remove(uid: friend.uid, name: friend.label);
    if (isDone && mounted) AppRoutes.close<void>(context);
  }

  void openDay(DayLog log) => unawaited(
    AppRoutes.sheet<void>(context, (_) => FriendDaySheet(log: log)),
  );

  @override
  void dispose() {
    activity.dispose();
    daysShown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    return PushlogPage(
      child: ValueListenableBuilder<Future<FriendActivity>>(
        valueListenable: activity,
        builder: (context, loading, _) => FutureBuilder<FriendActivity>(
          future: loading,
          builder: (context, snapshot) {
            final loaded = snapshot.data;
            final isWaiting = snapshot.connectionState != ConnectionState.done;
            return PageBody(
              children: [
                PageHeader(
                  trailing: SquareButton(
                    icon: AppIcons.more,
                    label: l10n.friendMore,
                    onPressed: () => unawaited(more()),
                  ),
                ),
                const SizedBox(height: 17),
                FriendHeading(friend: loaded?.profile ?? widget.friend),
                const SizedBox(height: 22),
                if (loaded != null && !isWaiting)
                  ...buildActivity(loaded)
                else if (isWaiting)
                  const Padding(
                    padding: EdgeInsets.only(top: 60),
                    child: Center(child: LoadingMarks()),
                  )
                else ...[
                  Text(
                    l10n.friendNotLoaded(widget.friend.label),
                    style: AppType.lead(theme.ink),
                  ),
                  const SizedBox(height: 4),
                  Text(l10n.didNotWorkHelp, style: AppType.body(theme.ink2)),
                  const SizedBox(height: 16),
                  PushlogButton(
                    label: l10n.tryAgain,
                    icon: AppIcons.again,
                    tone: ButtonTone.quiet,
                    size: ButtonSize.medium,
                    onPressed: () => activity.value = load(),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> buildActivity(FriendActivity loaded) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final name = widget.friend.label;
    final today = dateOnly(DateTime.now());
    final logs = DayLog.group(loaded.sessions).values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return [
      BlocBuilder<WorkoutBloc, WorkoutState>(
        builder: (context, workout) {
          if (workout is! WorkoutLoaded) return const SizedBox.shrink();
          final duel = WeekDuel.upTo(
            today,
            mine: workout.dayTotals,
            theirs: loaded.dayTotals,
          );
          final prospect = duel.prospect(l10n);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: WholeWords(
                  duel.headline(name, l10n),
                  style: AppType.number(29, color: theme.ink),
                ),
              ),
              if (prospect != null) ...[
                const SizedBox(height: 2),
                Text(prospect, style: AppType.body(theme.ink2)),
              ],
              const SizedBox(height: 10),
              DuelDays(
                duel: duel,
                name: name,
                marksOn: workout.marksOn,
              ),
            ],
          );
        },
      ),
      SectionHeading(l10n.friendSessions(name), top: 24),
      const SizedBox(height: 3),
      ColoredBox(color: theme.line, child: const SizedBox(height: 1)),
      if (logs.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Text(
            l10n.friendNoSessions,
            style: AppType.body(theme.ink2),
          ),
        ),
      ValueListenableBuilder<int>(
        valueListenable: daysShown,
        builder: (context, shown, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final log in logs.take(shown))
              FriendSessionRow(
                log: log,
                today: today,
                onTap: () => openDay(log),
              ),
            if (logs.length > shown) ...[
              const SizedBox(height: 14),
              PushlogButton(
                label: l10n.showEarlier,
                tone: ButtonTone.quiet,
                size: ButtonSize.medium,
                onPressed: () => daysShown.value = shown + firstDays * 2,
              ),
            ],
          ],
        ),
      ),
    ];
  }
}
