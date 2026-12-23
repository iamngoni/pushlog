//
//  pushlog
//  watch_entry.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';

part 'watch_entry.freezed.dart';
part 'watch_entry.g.dart';

/// Reps added with a button on the watch.
///
/// The watch keeps handing these over until it is told they arrived, so the
/// same one can come more than once. Its [id] is what stops it from being
/// counted twice.
@freezed
abstract class WatchEntry with _$WatchEntry {
  const factory WatchEntry({
    required String id,
    required int reps,

    /// Milliseconds since 1970.
    required int at,

    /// Whose reps they are. A watch can still be holding some from someone
    /// who has since signed out of the phone.
    String? owner,
  }) = _WatchEntry;

  const WatchEntry._();

  factory WatchEntry.fromJson(Map<String, dynamic> json) =>
      _$WatchEntryFromJson(json);

  /// Marks an id as the watch's own, so the phone can tell it which of them
  /// have arrived without sending every set in the history.
  static const String prefix = 'watch-';

  static bool isFromWatch(String id) => id.startsWith(prefix);

  WorkoutSession toSession() => WorkoutSession(
    id: id,
    date: DateTime.fromMillisecondsSinceEpoch(at),
    reps: reps,
    source: WorkoutSource.manual,
  );
}
