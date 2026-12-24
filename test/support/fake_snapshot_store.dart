//
//  pushlog
//  fake_snapshot_store.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:convert';

import 'package:pushlog/workout/models/data/workout_snapshot.dart';

/// One person's training as the server keeps it: the text that was sent, and
/// the rule that only a phone that has seen it may replace it.
class FakeSnapshotStore {
  String? _text;

  /// Every copy gets a name of its own, the way a content hash is one.
  int _copy = 0;

  int uploads = 0;

  String? get hash => _text == null ? null : 'copy-$_copy';

  WorkoutSnapshot? get snapshot => switch (_text) {
    final text? => WorkoutSnapshot.fromJson(
      jsonDecode(text) as Map<String, dynamic>,
    ),
    null => null,
  };

  /// As if another phone had just saved.
  set snapshot(WorkoutSnapshot? value) {
    _text = value == null ? null : jsonEncode(value.toJson());
    _copy++;
  }

  /// What a phone gets to read, or null when nothing is stored.
  Map<String, dynamic>? read() => switch (_text) {
    final text? => {
      'snapshot': jsonDecode(text),
      'meta': {'contentHash': hash},
    },
    null => null,
  };

  /// Null when another phone has saved since, and nothing was stored.
  Map<String, dynamic>? replace(Map<String, dynamic> body) {
    if (body.containsKey('basedOn') && body['basedOn'] != hash) return null;
    _text = jsonEncode(body['snapshot']);
    _copy++;
    uploads++;
    return {'status': 'stored', 'contentHash': hash};
  }
}
