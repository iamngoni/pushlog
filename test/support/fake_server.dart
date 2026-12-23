//
//  pushlog
//  fake_server.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:convert';
import 'dart:io';

import 'package:pushlog/auth/models/user_profile.dart';
import 'package:pushlog/core/services/pushlog_api_client.dart';
import 'package:pushlog/friends/models/friend_activity.dart';
import 'package:pushlog/weight/models/data/weight_entry.dart';
import 'package:pushlog/weight/models/data/weight_settings.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';
import 'package:pushlog/workout/models/data/workout_snapshot.dart';

typedef Answer = ({int status, Object? body});

/// Pushlog's server, kept in memory.
///
/// The app's own client talks to it. What a test presses goes out as JSON
/// and comes back as JSON, the way it does on a phone.
class FakeServer {
  FakeServer({required this.me});

  /// Whoever is signed in. Without a username they are new here.
  UserProfile me;

  /// Everyone else there is.
  final List<UserProfile> people = [];

  /// What the friends among them have been doing.
  final Map<String, FriendActivity> training = {};

  final Set<String> friends = {};
  final Set<String> incoming = {};
  final Set<String> outgoing = {};
  final Set<String> reported = {};

  final Map<String, int> weighIns = {};
  WeightSettings weightSettings = const WeightSettings();
  final List<FriendWeighIn> weightBoard = [];

  bool isReachable = true;
  bool isDeleted = false;

  /// Calls it cannot answer today, such as `GET /v1/friends`.
  final Set<String> failing = {};

  /// What was asked of it, oldest first.
  final List<String> calls = [];

  String? _snapshot;

  WorkoutSnapshot? get snapshot => switch (_snapshot) {
    final text? => WorkoutSnapshot.fromJson(
      jsonDecode(text) as Map<String, dynamic>,
    ),
    null => null,
  };

  set snapshot(WorkoutSnapshot? value) =>
      _snapshot = value == null ? null : jsonEncode(value.toJson());

  Future<PushlogApiResponse> answer({
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    String? body,
  }) async {
    if (!isReachable) throw const SocketException('No signal');
    calls.add('$method ${uri.path}');
    if (failing.contains(calls.last)) {
      return const PushlogApiResponse(statusCode: 503, body: '');
    }
    final sent = body == null
        ? const <String, dynamic>{}
        : jsonDecode(body) as Map<String, dynamic>;
    final reply = _route(
      '$method ${uri.path}',
      query: uri.queryParameters,
      sent: sent,
    );
    return PushlogApiResponse(
      statusCode: reply.status,
      body: reply.body == null ? '' : jsonEncode(reply.body),
    );
  }

  Answer _route(
    String call, {
    required Map<String, String> query,
    required Map<String, dynamic> sent,
  }) {
    switch (call) {
      case 'GET /v1/profile' || 'PUT /v1/profile':
        return _ok({'profile': me.toJson()});
      case 'PUT /v1/profile/username':
        return _claim(sent['username'] as String);
      case 'GET /v1/users/search':
        return _ok({
          'profiles': [
            for (final person in people)
              if (person.usernameLower!.contains(query['q']!) &&
                  !reported.contains(person.uid))
                _seenByOthers(person),
          ],
        });

      case 'GET /v1/friends':
        return _ok({
          'friends': [for (final uid in friends) _seenByOthers(_person(uid))],
        });
      case 'DELETE /v1/friends':
        friends.remove(sent['friendUid']);
        return _done;
      case 'GET /v1/friend-requests':
        final waiting = query['direction'] == 'incoming' ? incoming : outgoing;
        return _ok({
          'requests': [
            for (final uid in waiting)
              {
                ..._seenByOthers(_person(uid)),
                'createdAt': DateTime.now().toUtc().toIso8601String(),
              },
          ],
        });
      case 'POST /v1/friend-requests':
        outgoing.add(sent['receiverUid'] as String);
        return (status: 201, body: {'status': 'pending'});
      case 'POST /v1/friend-requests/accept':
        final uid = sent['requesterUid'] as String;
        if (!incoming.remove(uid)) return _missing('request_not_found');
        friends.add(uid);
        return _ok({'status': 'accepted'});
      case 'POST /v1/friend-requests/decline':
        incoming.remove(sent['requesterUid']);
        return _done;
      case 'POST /v1/friend-requests/cancel':
        outgoing.remove(sent['receiverUid']);
        return _done;
      case 'POST /v1/reports':
        final uid = sent['reportedUid'] as String;
        reported.add(uid);
        friends.remove(uid);
        incoming.remove(uid);
        outgoing.remove(uid);
        return (status: 201, body: {'status': 'reported'});

      case 'GET /v1/workout-snapshot':
        final stored = _snapshot;
        return stored == null
            ? _missing('snapshot_not_found')
            : _ok({'snapshot': jsonDecode(stored)});
      case 'PUT /v1/workout-snapshot':
        _snapshot = jsonEncode(sent['snapshot']);
        return _ok({'status': 'stored'});

      case 'GET /v1/weight/entries':
        return _ok({
          'entries': [
            for (final day in weighIns.keys.toList()..sort())
              {
                'recordedOn': day,
                'weightGrams': weighIns[day],
                'updatedAt': '',
              },
          ],
        });
      case 'PUT /v1/weight/entries':
        weighIns[sent['recordedOn'] as String] = sent['weightGrams'] as int;
        return _ok({...sent, 'updatedAt': ''});
      case 'GET /v1/weight/settings':
        return _ok(weightSettings.toJson()..remove('dirty'));
      case 'PUT /v1/weight/settings':
        weightSettings = WeightSettings.fromJson(sent);
        return _ok(weightSettings.toJson()..remove('dirty'));
      case 'GET /v1/weight/friends':
        return _ok({
          'entries': [
            for (final entry in weightBoard)
              if (friends.contains(entry.uid))
                {
                  'uid': entry.uid,
                  'username': entry.username,
                  'goal': entry.goal,
                  'signedChangeGrams': entry.signedChangeGrams,
                  'weighInCount': entry.weighInCount,
                  'latestWeightGrams': ?entry.latestWeightGrams,
                },
          ],
        });
      case 'DELETE /v1/weight':
        weighIns.clear();
        weightSettings = const WeightSettings();
        return _done;

      case 'DELETE /v1/account':
        isDeleted = true;
        _snapshot = null;
        weighIns.clear();
        friends.clear();
        return _done;
    }
    const friend = 'GET /v1/friends/';
    if (call.startsWith(friend)) {
      return _activity(call.substring(friend.length));
    }
    return _missing('not_found');
  }

  Answer _claim(String username) {
    final lower = username.toLowerCase();
    if (people.any((person) => person.usernameLower == lower)) {
      return _refused(409, 'username_taken', 'That username is taken.');
    }
    me = UserProfile(
      uid: me.uid,
      email: me.email,
      displayName: me.displayName,
      photoUrl: me.photoUrl,
      username: username,
      usernameLower: lower,
    );
    return _ok({'profile': me.toJson()});
  }

  Answer _activity(String uid) {
    final known = training[uid];
    if (known == null || !friends.contains(uid)) {
      return _missing('friend_not_found');
    }
    return _ok({
      'profile': _seenByOthers(_person(uid)),
      'dayTotals': known.dayTotals,
      'sessions': [
        for (final session in known.sessions) _sharedWithFriends(session),
      ],
    });
  }

  UserProfile _person(String uid) =>
      people.firstWhere((person) => person.uid == uid);

  Map<String, dynamic> _seenByOthers(UserProfile person) =>
      person.toJson()..remove('email');

  /// How deep each rep went is not among these.
  Map<String, dynamic> _sharedWithFriends(WorkoutSession session) => {
    for (final MapEntry(:key, :value) in session.toJson().entries)
      if (const {
        'id',
        'date',
        'reps',
        'source',
        'duration',
        'averageRepDuration',
        'manualAdjustments',
        'effortScore',
        'latestHeartRate',
        'activeCalories',
      }.contains(key))
        key: value,
  };

  static const Answer _done = (status: 204, body: null);

  Answer _ok(Map<String, dynamic> body) => (status: 200, body: body);

  Answer _missing(String code) => _refused(404, code, 'Not found.');

  Answer _refused(int status, String code, String message) => (
    status: status,
    body: {
      'error': {'code': code, 'message': message},
    },
  );
}
