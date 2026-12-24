//
//  pushlog
//  you_page.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/core/views/widgets/page_body.dart';
import 'package:pushlog/settings/views/widgets/account_group.dart';
import 'package:pushlog/settings/views/widgets/data_group.dart';
import 'package:pushlog/settings/views/widgets/devices_group.dart';
import 'package:pushlog/settings/views/widgets/friends_group.dart';
import 'package:pushlog/settings/views/widgets/rep_field.dart';
import 'package:pushlog/settings/views/widgets/training_group.dart';
import 'package:pushlog/settings/views/widgets/version_line.dart';
import 'package:pushlog/settings/views/widgets/you_heading.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// Everything someone has done, and everything they can change.
class YouPage extends StatefulWidget {
  const YouPage({required this.day, super.key});

  final DateTime day;

  @override
  State<YouPage> createState() => _YouPageState();
}

class _YouPageState extends State<YouPage> {
  WorkoutLoaded? counted;
  List<RepMark> latest = const [];

  /// Years of reps are only gone through again when there are new ones.
  List<RepMark> latestOf(WorkoutLoaded state) {
    final last = counted;
    if (last == null ||
        !identical(last.sessions, state.sessions) ||
        !identical(last.dayTotals, state.dayTotals)) {
      latest = state.latestReps(atMost: RepField.most);
      counted = state;
    }
    return latest;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final state = context.watch<WorkoutBloc>().state;
    if (auth is! AuthAuthenticated || state is! WorkoutLoaded) {
      return const SizedBox.shrink();
    }
    final preferences = state.preferences;
    return PageBody(
      top: 2,
      bottom: 22,
      children: [
        YouHeading(profile: auth.profile),
        const SizedBox(height: 12),
        RepField(total: state.totalAllTime, latest: latestOf(state)),
        TrainingGroup(day: widget.day, preferences: preferences),
        FriendsGroup(preferences: preferences),
        DevicesGroup(preferences: preferences),
        DataGroup(state: state),
        AccountGroup(profile: auth.profile),
        const SizedBox(height: 14),
        const VersionLine(),
      ],
    );
  }
}
