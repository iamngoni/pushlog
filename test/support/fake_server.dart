//
//  pushlog
//  fake_server.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:pushlog/auth/models/user_profile.dart';
import 'package:pushlog/core/services/pushlog_api_client.dart';
import 'package:pushlog/friends/models/friend_activity.dart';
import 'package:pushlog/weight/models/data/weight_entry.dart';
import 'package:pushlog/weight/models/data/weight_settings.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';
import 'package:pushlog/workout/models/data/workout_snapshot.dart';

import 'fake_account.dart';
import 'fake_snapshot_store.dart';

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

  /// Set when it does what it is asked, and nobody hears back.
  bool losesAnswers = false;

  /// Whether their account is gone, with all that was in it.
  bool isDeleted = false;

  /// The last token anyone had when it went. That one is turned away, and so
  /// are all before it.
  int _lastRefused = 0;

  /// Calls it cannot answer today, such as `GET /v1/friends`.
  final Set<String> failing = {};

  /// Set to hold every answer back until it completes.
  Completer<void>? holding;

  /// How many sets one person can have here.
  int mostSets = 100000;

  /// What was asked of it, oldest first.
  final List<String> calls = [];

  final FakeSnapshotStore _store = FakeSnapshotStore();

  WorkoutSnapshot? get snapshot => _store.snapshot;

  set snapshot(WorkoutSnapshot? value) => _store.snapshot = value;

  Future<PushlogApiResponse> answer({
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    String? body,
  }) async {
    if (!isReachable) throw const SocketException('No signal');
    await holding?.future;
    calls.add('$method ${uri.path}');
    if (failing.contains(calls.last)) {
      return const PushlogApiResponse(statusCode: 503, body: '');
    }
    final sent = body == null
        ? const <String, dynamic>{}
        : jsonDecode(body) as Map<String, dynamic>;
    final reply = _route(
      '$method ${uri.path}',
      token: int.parse(
        headers[HttpHeaders.authorizationHeader]!.split('-').last,
      ),
      query: uri.queryParameters,
      sent: sent,
    );
    if (losesAnswers) throw const SocketException('The signal went');
    return PushlogApiResponse(
      statusCode: reply.status,
      body: reply.body == null ? '' : jsonEncode(reply.body),
    );
  }

  /// Lets go of everything they have, as when they ask for it on any phone.
  void deleteAccount() {
    isDeleted = true;
    _lastRefused = FakePerson.tokensGiven;
    snapshot = null;
    weighIns.clear();
    weightSettings = const WeightSettings();
    friends.clear();
    me = UserProfile(uid: me.uid, email: me.email);
  }

  /// They sign in again after that on another phone, pick a name, and train.
  void startAgain(String username, WorkoutSnapshot training) {
    isDeleted = false;
    me = UserProfile(
      uid: me.uid,
      email: me.email,
      username: username,
      usernameLower: username.toLowerCase(),
    );
    snapshot = training;
  }

  Answer _route(
    String call, {
    required int token,
    required Map<String, String> query,
    required Map<String, dynamic> sent,
  }) {
    if (call != 'DELETE /v1/account') {
      if (token <= _lastRefused) {
        return _refused(
          401,
          'account_deleted',
          'This account has been deleted.',
        );
      }
      // Someone with a newer one is new here.
      isDeleted = false;
    }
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
                _seenByStrangers(person),
          ],
        });

      case 'GET /v1/friends':
        return _ok({
          'friends': [for (final uid in friends) _seenByFriends(_person(uid))],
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
                ..._seenByStrangers(_person(uid)),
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
        final stored = _store.read();
        return stored == null ? _missing('snapshot_not_found') : _ok(stored);
      case 'PUT /v1/workout-snapshot':
        final training = sent['snapshot'] as Map<String, dynamic>;
        if ((training['sessions'] as List).length > mostSets) {
          return _refused(413, 'snapshot_too_large', 'Too long to back up.');
        }
        final answer = _store.replace(sent);
        return answer == null
            ? _refused(409, 'snapshot_changed', 'Another device has saved.')
            : _ok(answer);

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
        deleteAccount();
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
      'profile': _seenByFriends(_person(uid)),
      'dayTotals': known.dayTotals,
      'sessions': [
        for (final session in known.sessions) _sharedWithFriends(session),
      ],
    });
  }

  UserProfile _person(String uid) =>
      people.firstWhere((person) => person.uid == uid);

  Map<String, dynamic> _seenByFriends(UserProfile person) =>
      person.toJson()..remove('email');

  /// A username and a photo, and nothing about how much they train.
  Map<String, dynamic> _seenByStrangers(UserProfile person) => {
    ..._seenByFriends(person),
    'displayName': null,
    'todayCount': 0,
    'weekCount': 0,
    'totalAllTime': 0,
    'bestDay': 0,
    'streak': 0,
  };

  /// The count and how it was made. Nothing else about a set gets out.
  Map<String, dynamic> _sharedWithFriends(WorkoutSession session) => {
    for (final MapEntry(:key, :value) in session.toJson().entries)
      if (const {
        'id',
        'date',
        'reps',
        'source',
        'manualAdjustments',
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
