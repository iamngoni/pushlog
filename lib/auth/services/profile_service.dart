import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:pushlog/auth/models/user_profile.dart';
import 'package:pushlog/core/services/pushlog_api_client.dart';
import 'package:pushlog/core/services/storage_service.dart';
import 'package:pushlog/friends/models/friend_activity.dart';
import 'package:pushlog/friends/models/friend_profile.dart';
import 'package:pushlog/friends/models/friend_request.dart';

class UsernameClaimResult {
  const UsernameClaimResult._({
    required this.success,
    this.message,
  });

  const UsernameClaimResult.success() : this._(success: true);

  const UsernameClaimResult.failure(String message)
    : this._(success: false, message: message);

  final bool success;
  final String? message;
}

class ProfileService {
  ProfileService(this._api, {required StorageService storage})
    : _storage = storage;

  static const String _storageKey = 'pushlog_profile';
  static const String _deletedKey = 'pushlog_deleted';

  final PushlogApiClient _api;
  final StorageService _storage;
  final StreamController<UserProfile> _profileUpdates =
      StreamController<UserProfile>.broadcast();
  UserProfile? _cachedProfile;

  /// The person with this [uid] as the server last knew them, if they were
  /// the last one signed in on this phone. Answers without a connection.
  UserProfile? remembered(String uid) {
    final cached = _cachedProfile;
    if (cached != null) return cached.uid == uid ? cached : null;
    final stored = _storage.getString(_storageKey);
    if (stored == null) return null;
    try {
      final profile = UserProfile.fromJson(
        jsonDecode(stored) as Map<String, dynamic>,
      );
      return profile.uid == uid ? _cachedProfile = profile : null;
    } on Object {
      // Written by some other version. The server still has the real one.
      return null;
    }
  }

  /// The profile as it is now, and again each time it changes.
  Stream<UserProfile> watchProfile(String uid) => Stream.multi((listener) {
    final updates = _profileUpdates.stream
        .where((profile) => profile.uid == uid)
        .listen(listener.add);
    listener.onCancel = updates.cancel;
    final known = remembered(uid);
    if (known != null) {
      listener.add(known);
    } else {
      unawaited(
        _loadOwnProfile().then<void>((_) {}, onError: listener.addError),
      );
    }
  });

  Future<void> ensureProfileShell(User user) async {
    try {
      final response = await _api.put('/v1/profile');
      _cacheProfile(_profileFromResponse(response));
    } on PushlogApiException catch (error) {
      if (error.code == 'account_deleted') await _rememberDeleted(user.uid);
      rethrow;
    }
  }

  Future<UsernameClaimResult> claimUsername({
    required User user,
    required String username,
  }) async {
    final normalized = normalizeUsername(username);
    if (normalized == null) {
      return const UsernameClaimResult.failure(
        'Use 3-20 letters, numbers, or underscores.',
      );
    }

    try {
      final response = await _api.put(
        '/v1/profile/username',
        body: {'username': username.trim()},
      );
      _cacheProfile(_profileFromResponse(response));
      return const UsernameClaimResult.success();
    } on PushlogApiException catch (error) {
      if (error.code == 'username_taken' || error.code == 'invalid_username') {
        return UsernameClaimResult.failure(error.message);
      }
      return const UsernameClaimResult.failure(
        'Unable to claim username right now.',
      );
    } on Exception {
      // No signal, or no answer in time. Left alone, the button would turn
      // for ever.
      return const UsernameClaimResult.failure(
        'Couldn’t reach Pushlog. Check your connection and try again.',
      );
    }
  }

  Future<List<UserProfile>> searchUsersByUsername(
    String query, {
    required String excludeUid,
  }) async {
    final normalized = query.trim().toLowerCase();
    if (normalized.length < 2) return const [];
    final response = await _api.get(
      '/v1/users/search',
      query: {'q': normalized},
    );
    return _profileList(
      response['profiles'],
    ).where((profile) => profile.uid != excludeUid).toList();
  }

  Future<List<FriendProfile>> loadFriends({
    required UserProfile me,
    required int todayCount,
    required int weekCount,
    required int totalAllTime,
  }) async {
    final now = DateTime.now();
    final response = await _api.get(
      '/v1/friends',
      query: {
        'dayKey': _dayKey(now),
        'weekKey': _dayKey(
          DateTime(now.year, now.month, now.day).subtract(
            Duration(days: now.weekday - 1),
          ),
        ),
      },
    );
    final entries =
        <FriendProfile>[
          FriendProfile.fromUserProfile(
            me,
            isMe: true,
            todayCount: todayCount,
            weekCount: weekCount,
            totalAllTime: totalAllTime,
          ),
          ..._profileList(response['friends']).map(
            FriendProfile.fromUserProfile,
          ),
        ]..sort(
          (left, right) => right.todayCount.compareTo(left.todayCount),
        );
    return entries;
  }

  Future<FriendActivity> loadFriendActivity(String friendUid) async {
    final response = await _api.get(
      '/v1/friends/${Uri.encodeComponent(friendUid)}',
    );
    return FriendActivity.fromJson(response);
  }

  Future<List<FriendRequest>> loadIncomingFriendRequests({
    required String ownerUid,
  }) async {
    return _loadRequests('incoming');
  }

  Future<List<FriendRequest>> loadOutgoingFriendRequests({
    required String ownerUid,
  }) async {
    return _loadRequests('outgoing');
  }

  Future<void> sendFriendRequest({
    required UserProfile requester,
    required UserProfile receiver,
  }) async {
    if (requester.uid == receiver.uid) return;
    await _api.post(
      '/v1/friend-requests',
      body: {'receiverUid': receiver.uid},
    );
  }

  Future<void> acceptFriendRequest({
    required UserProfile receiver,
    required FriendRequest requester,
  }) async {
    if (receiver.uid == requester.uid) return;
    await _api.post(
      '/v1/friend-requests/accept',
      body: {'requesterUid': requester.uid},
    );
  }

  Future<void> declineFriendRequest({
    required String ownerUid,
    required String requesterUid,
  }) async {
    await _api.post(
      '/v1/friend-requests/decline',
      body: {'requesterUid': requesterUid},
    );
  }

  Future<void> cancelFriendRequest({
    required String ownerUid,
    required String receiverUid,
  }) async {
    await _api.post(
      '/v1/friend-requests/cancel',
      body: {'receiverUid': receiverUid},
    );
  }

  Future<void> revokeFriendship({
    required String ownerUid,
    required String friendUid,
  }) async {
    await _api.delete('/v1/friends', body: {'friendUid': friendUid});
  }

  Future<void> removeFriend({
    required String ownerUid,
    required String friendUid,
  }) async {
    await revokeFriendship(ownerUid: ownerUid, friendUid: friendUid);
  }

  Future<void> reportAndBlockUser({required String reportedUid}) async {
    await _api.post(
      '/v1/reports',
      body: {
        'reportedUid': reportedUid,
        'reason': 'safety_concern',
      },
    );
  }

  /// Whether the account with this [uid] has been deleted, here or on another
  /// phone, and this phone has yet to finish with it.
  bool isDeleted(String uid) => _storage.getString(_deletedFor(uid)) != null;

  /// Deletes everything the server has of them. [isDeleted] from then on,
  /// until [finishDeleting].
  Future<void> deleteAccountData({required String uid}) async {
    await _api.delete('/v1/account');
    await _rememberDeleted(uid);
  }

  /// Whether they picked a name after their account was deleted.
  ///
  /// The server makes room again for any phone that is still signed in, and
  /// takes back what that one had. Only a person can pick a name, so with one
  /// it is an account they are using and not a leftover.
  Future<bool> hasStartedAgain(User user) async {
    // An older token is turned away for what happened before, and says
    // nothing about what came after.
    await user.getIdToken(true);
    try {
      final response = await _api.get('/v1/profile');
      return !_profileFromResponse(response).needsUsername;
    } on PushlogApiException catch (error) {
      if (error.code == 'account_deleted') return false;
      rethrow;
    }
  }

  /// This phone has nothing left of the deleted account with this [uid].
  Future<void> finishDeleting(String uid) => _storage.remove(_deletedFor(uid));

  /// Whoever was signed in here has left.
  Future<void> forget() async {
    _cachedProfile = null;
    await _storage.remove(_storageKey);
  }

  static String? normalizeUsername(String input) {
    final lowered = input.trim().toLowerCase();
    return RegExp(r'^[a-z0-9_]{3,20}$').hasMatch(lowered) ? lowered : null;
  }

  /// The server turns away tokens from before the deletion, and those last an
  /// hour. After that, someone whose sign-in is still there looks new to it,
  /// and this phone would send it back all that they had deleted.
  Future<void> _rememberDeleted(String uid) =>
      _storage.setString(_deletedFor(uid), 'true');

  String _deletedFor(String uid) => '$_deletedKey.$uid';

  Future<UserProfile> _loadOwnProfile() async {
    final response = await _api.get('/v1/profile');
    final profile = _profileFromResponse(response);
    _cacheProfile(profile);
    return profile;
  }

  Future<List<FriendRequest>> _loadRequests(String direction) async {
    final response = await _api.get(
      '/v1/friend-requests',
      query: {'direction': direction},
    );
    final requests = response['requests'];
    if (requests is! List) return const [];
    return requests
        .whereType<Map<String, dynamic>>()
        .map(FriendRequest.fromJson)
        .toList();
  }

  UserProfile _profileFromResponse(Map<String, dynamic> response) {
    final value = response['profile'];
    if (value is! Map<String, dynamic>) {
      throw const PushlogApiException(
        statusCode: 502,
        code: 'invalid_response',
        message: 'Pushlog returned an invalid profile.',
      );
    }
    return UserProfile.fromJson(value);
  }

  List<UserProfile> _profileList(Object? value) {
    if (value is! List) return const [];
    return value
        .whereType<Map<String, dynamic>>()
        .map(UserProfile.fromJson)
        .toList();
  }

  void _cacheProfile(UserProfile profile) {
    _cachedProfile = profile;
    unawaited(_storage.setString(_storageKey, jsonEncode(profile.toJson())));
    _profileUpdates.add(profile);
  }

  String _dayKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
