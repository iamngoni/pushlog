//
//  pushlog
//  watch_link.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:pushlog/platform/watch/watch_service.dart';
import 'package:pushlog/platform/watch/watch_state.dart';
import 'package:pushlog/platform/watch/watch_today.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// Keeps the watch and the phone agreeing about today.
///
/// The watch cannot see the training log. It is told what today looks like
/// each time that changes, and reps added on it are brought into the log.
class WatchLink {
  WatchLink({
    required WatchService watch,
    required WorkoutBloc workout,
    required String owner,
    DateTime Function() clock = DateTime.now,
  }) : _watch = watch,
       _workout = workout,
       _owner = owner,
       _now = clock;

  void open() {
    _changes ??= _workout.stream.listen((_) => catchUp());
    _reports ??= _watch.statuses().listen(
      (status) {
        if (status.waitingEntries > 0) unawaited(_takeIn());
      },
      onError: (_) {},
    );
    catchUp();
  }

  /// Something may have changed: a set was saved, the app came back to the
  /// front, or a new day began.
  void catchUp() {
    if (_isClosed) return;
    _show();
    unawaited(_takeIn());
  }

  Future<void> close() async {
    _isClosed = true;
    await _changes?.cancel();
    await _reports?.cancel();
  }

  void _show() {
    final state = _workout.state;
    if (state is! WorkoutLoaded) return;
    final today = WatchToday.of(state, _now(), owner: _owner);
    if (today == _shown) return;
    _shown = today;
    unawaited(_watch.showToday(today));
  }

  /// Hands new reps to the log, and lets go of the ones it already has.
  ///
  /// An entry is only let go of on a later pass, once it is in the log.
  /// Being closed half way through means it is brought in again, and its id
  /// keeps it from counting twice.
  Future<void> _takeIn() async {
    if (_isTakingIn || _isClosed) return;
    _isTakingIn = true;
    try {
      final waiting = await _watch.waitingEntries();
      final state = _workout.state;
      if (waiting.isEmpty || state is! WorkoutLoaded || _isClosed) return;
      final known = {
        for (final session in state.sessions) session.id,
        ...state.deletedSessionIds,
      };
      final settled = [
        for (final entry in waiting)
          if (known.contains(entry.id) || !_isWanted(entry.owner, entry.reps))
            entry.id,
      ];
      final arrived = [
        for (final entry in waiting)
          if (!settled.contains(entry.id)) entry.toSession(),
      ];
      if (settled.isNotEmpty) await _watch.entriesKept(settled);
      if (arrived.isNotEmpty && !_isClosed) {
        _workout.add(BringInSessionsEvent(arrived));
      }
    } finally {
      _isTakingIn = false;
    }
  }

  bool _isWanted(String? owner, int reps) =>
      reps > 0 && (owner == null || owner == _owner);

  final WatchService _watch;
  final WorkoutBloc _workout;
  final String _owner;
  final DateTime Function() _now;

  StreamSubscription<WorkoutState>? _changes;
  StreamSubscription<WatchStatus>? _reports;
  WatchToday? _shown;
  bool _isTakingIn = false;
  bool _isClosed = false;
}
