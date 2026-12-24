//
//  pushlog
//  friend_actions.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/auth/models/user_profile.dart';
import 'package:pushlog/auth/state/auth_cubit.dart';
import 'package:pushlog/core/views/widgets/confirm_sheet.dart';
import 'package:pushlog/core/views/widgets/notice.dart';
import 'package:pushlog/friends/models/friend_request.dart';
import 'package:pushlog/friends/state/friends_cubit.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// Everything one person can do about another, with the question asked
/// first where it cannot be taken back, and a message when it fails.
///
/// Each returns whether it was done.
class FriendActions {
  const FriendActions(this.context);

  final BuildContext context;

  Future<bool> send(UserProfile person) => _attempt(
    (me, todayCount) => context.read<FriendsCubit>().sendFriendRequest(
      me: me,
      todayCount: todayCount,
      receiver: person,
    ),
    done: context.l10n.requestSentTo(person.publicLabel),
  );

  Future<bool> accept(FriendRequest request) => _attempt(
    (me, todayCount) => context.read<FriendsCubit>().acceptFriendRequest(
      me: me,
      todayCount: todayCount,
      requester: request,
    ),
    done: context.l10n.nowFriends(request.label),
  );

  /// Decline sits right beside Accept, and only the other person can undo
  /// it.
  Future<bool> decline(FriendRequest request) async {
    final l10n = context.l10n;
    final isSure = await ConfirmSheet.ask(
      context,
      title: l10n.declineTitle(request.label),
      message: l10n.declineHelp,
      confirmLabel: l10n.decline,
    );
    if (!isSure || !context.mounted) return false;
    return _attempt(
      (me, todayCount) => context.read<FriendsCubit>().declineFriendRequest(
        me: me,
        todayCount: todayCount,
        requesterUid: request.uid,
      ),
    );
  }

  Future<bool> cancel(FriendRequest request) async {
    final l10n = context.l10n;
    final isSure = await ConfirmSheet.ask(
      context,
      title: l10n.cancelRequestTitle(request.label),
      message: l10n.cancelRequestHelp,
      confirmLabel: l10n.cancelRequest,
      // "Cancel" would read as both answers here.
      cancelLabel: l10n.keepIt,
      losesSomething: false,
    );
    if (!isSure || !context.mounted) return false;
    return _attempt(
      (me, todayCount) => context.read<FriendsCubit>().cancelFriendRequest(
        me: me,
        todayCount: todayCount,
        receiverUid: request.uid,
      ),
    );
  }

  Future<bool> remove({required String uid, required String name}) async {
    final l10n = context.l10n;
    final isSure = await ConfirmSheet.ask(
      context,
      title: l10n.removeTitle(name),
      message: l10n.removeHelp,
      confirmLabel: l10n.remove,
    );
    if (!isSure || !context.mounted) return false;
    return _attempt(
      (me, todayCount) => context.read<FriendsCubit>().removeFriend(
        me: me,
        todayCount: todayCount,
        friendUid: uid,
      ),
    );
  }

  Future<bool> report({required String uid, required String name}) async {
    final l10n = context.l10n;
    final isSure = await ConfirmSheet.ask(
      context,
      title: l10n.reportTitle(name),
      message: l10n.reportHelp,
      confirmLabel: l10n.reportAction,
    );
    if (!isSure || !context.mounted) return false;
    return _attempt(
      (me, todayCount) => context.read<FriendsCubit>().reportAndBlock(
        me: me,
        todayCount: todayCount,
        reportedUid: uid,
      ),
      done: l10n.reportDone,
      doneDetail: l10n.reportDoneHelp,
      failed: l10n.reportFailed,
    );
  }

  Future<bool> _attempt(
    Future<void> Function(UserProfile me, int todayCount) action, {
    String? done,
    String? doneDetail,
    String? failed,
  }) async {
    final l10n = context.l10n;
    final auth = context.read<AuthCubit>().state;
    final workout = context.read<WorkoutBloc>().state;
    if (auth is! AuthAuthenticated) return false;
    try {
      await action(
        auth.profile,
        workout is WorkoutLoaded ? workout.todayCount : 0,
      );
      if (done != null && context.mounted) {
        Notice.show(context, done, detail: doneDetail);
      }
      return true;
    } on Exception {
      if (context.mounted) {
        Notice.problem(
          context,
          failed ?? l10n.didNotWork,
          detail: l10n.didNotWorkHelp,
        );
      }
      return false;
    }
  }
}
