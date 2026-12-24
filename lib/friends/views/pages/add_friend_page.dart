//
//  pushlog
//  add_friend_page.dart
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
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/button_size.dart';
import 'package:pushlog/core/views/widgets/button_tone.dart';
import 'package:pushlog/core/views/widgets/loading_marks.dart';
import 'package:pushlog/core/views/widgets/page_body.dart';
import 'package:pushlog/core/views/widgets/page_header.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/core/views/widgets/pushlog_page.dart';
import 'package:pushlog/core/views/widgets/section_heading.dart';
import 'package:pushlog/friends/state/friends_cubit.dart';
import 'package:pushlog/friends/views/widgets/friend_actions.dart';
import 'package:pushlog/friends/views/widgets/friend_request_block.dart';
import 'package:pushlog/friends/views/widgets/person_row.dart';
import 'package:pushlog/friends/views/widgets/username_field.dart';
import 'package:pushlog/l10n/l10n.dart';

/// Everyone who is, could be, or is waiting to be a friend.
class AddFriendPage extends StatefulWidget {
  const AddFriendPage({this.isSearching = false, super.key});

  /// Opens with the keyboard up.
  final bool isSearching;

  @override
  State<AddFriendPage> createState() => _AddFriendPageState();
}

class _AddFriendPageState extends State<AddFriendPage> {
  late final FriendsCubit friends = context.read<FriendsCubit>();
  late final AuthCubit auth = context.read<AuthCubit>();
  final TextEditingController typed = TextEditingController();

  /// People something is being done about, so it cannot be done twice.
  final ValueNotifier<Set<String>> busy = ValueNotifier(const {});

  Timer? pause;

  /// Long enough that typing a name asks once and not eight times.
  static const Duration typingPause = Duration(milliseconds: 280);

  void look(String text) {
    pause?.cancel();
    if (text.length < 2) return search(text);
    pause = Timer(typingPause, () => search(text));
  }

  void search(String text) {
    final state = auth.state;
    if (state is! AuthAuthenticated) return;
    unawaited(friends.search(me: state.profile, query: text));
  }

  Future<void> handle(
    String uid,
    Future<bool> Function(FriendActions actions) action,
  ) async {
    if (busy.value.contains(uid)) return;
    busy.value = {...busy.value, uid};
    await action(FriendActions(context));
    if (mounted) busy.value = {...busy.value}..remove(uid);
  }

  @override
  void dispose() {
    pause?.cancel();
    typed.dispose();
    busy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    return PushlogPage(
      child: ListenableBuilder(
        listenable: Listenable.merge([busy, typed]),
        builder: (context, _) => BlocBuilder<FriendsCubit, FriendsState>(
          builder: (context, state) {
            final busy = this.busy.value;
            final accepted = [
              for (final entry in state.leaderboard)
                if (!entry.isMe) entry,
            ];
            return PageBody(
              children: [
                PageHeader(title: l10n.addFriend),
                const SizedBox(height: 18),
                for (final request in state.incomingRequests)
                  FriendRequestBlock(
                    key: ValueKey(request.uid),
                    request: request,
                    isBusy: busy.contains(request.uid),
                    onAccept: () => unawaited(
                      handle(request.uid, (act) => act.accept(request)),
                    ),
                    onDecline: () => unawaited(
                      handle(request.uid, (act) => act.decline(request)),
                    ),
                  ),
                UsernameField(
                  controller: typed,
                  isFocused: widget.isSearching,
                  onChanged: look,
                ),
                const SizedBox(height: 6),
                ...buildResults(state, busy),
                if (state.outgoingRequests.isNotEmpty) ...[
                  SectionHeading(l10n.waitingForReply),
                  for (final (index, request) in state.outgoingRequests.indexed)
                    PersonRow(
                      name: request.label,
                      photoUrl: request.photoUrl,
                      hasRule: index < state.outgoingRequests.length - 1,
                      actions: [
                        smallButton(
                          l10n.cancel,
                          isBusy: busy.contains(request.uid),
                          onPressed: () =>
                              handle(request.uid, (act) => act.cancel(request)),
                        ),
                      ],
                    ),
                ],
                if (accepted.isNotEmpty) ...[
                  SectionHeading(l10n.canSeeYourReps),
                  for (final (index, friend) in accepted.indexed)
                    PersonRow(
                      name: friend.label,
                      photoUrl: friend.photoUrl,
                      hasRule: index < accepted.length - 1,
                      actions: [
                        smallButton(
                          l10n.report,
                          isDisabled: busy.contains(friend.uid),
                          onPressed: () => handle(
                            friend.uid,
                            (act) => act.report(
                              uid: friend.uid,
                              name: friend.label,
                            ),
                          ),
                        ),
                        smallButton(
                          l10n.remove,
                          isDisabled: busy.contains(friend.uid),
                          onPressed: () => handle(
                            friend.uid,
                            (act) => act.remove(
                              uid: friend.uid,
                              name: friend.label,
                            ),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 12),
                  Text(l10n.removeNote, style: AppType.note(theme.ink2)),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget smallButton(
    String label, {
    required Future<void> Function() onPressed,
    bool isBusy = false,
    bool isDisabled = false,
    ButtonTone tone = ButtonTone.quiet,
  }) => PushlogButton(
    label: label,
    tone: tone,
    size: ButtonSize.small,
    expand: false,
    isBusy: isBusy,
    onPressed: isDisabled ? null : () => unawaited(onPressed()),
  );

  List<Widget> buildResults(FriendsState state, Set<String> busy) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final query = typed.text.trim();

    Widget note(String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(text, style: AppType.meta(theme.ink2)),
    );

    if (query.isEmpty) return const [];
    if (query.length < 2) return [note(l10n.searchShort)];
    // Still typing, or still asking about what was typed.
    if (state.isSearching || state.searchQuery.trim() != query) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 18),
          child: Center(child: LoadingMarks()),
        ),
      ];
    }
    if (state.hasSearchFailed) return [note(l10n.searchFailed)];
    if (state.searchResults.isEmpty) return [note(l10n.searchNobody)];
    return [
      for (final (index, person) in state.searchResults.indexed)
        PersonRow(
          name: person.publicLabel,
          hasRule: index < state.searchResults.length - 1,
          actions: [actionFor(person, state, busy)],
        ),
    ];
  }

  Widget actionFor(UserProfile person, FriendsState state, Set<String> busy) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    final isBusy = busy.contains(person.uid);
    if (state.friendIds.contains(person.uid)) {
      return Text(l10n.alreadyFriends, style: AppType.meta(theme.ink2));
    }
    if (state.outgoingRequestIds.contains(person.uid)) {
      return Text(l10n.requestWaiting, style: AppType.meta(theme.ink2));
    }
    for (final request in state.incomingRequests) {
      if (request.uid != person.uid) continue;
      return smallButton(
        l10n.accept,
        tone: ButtonTone.main,
        isBusy: isBusy,
        onPressed: () => handle(person.uid, (act) => act.accept(request)),
      );
    }
    return smallButton(
      l10n.sendRequest,
      isBusy: isBusy,
      onPressed: () => handle(person.uid, (act) => act.send(person)),
    );
  }
}
