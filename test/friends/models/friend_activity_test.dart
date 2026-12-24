import 'package:glados/glados.dart';
import 'package:pushlog/friends/models/friend_activity.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';

import '../../support/generators.dart';

void main() {
  test('parses a friend and their sets', () {
    final activity = FriendActivity.fromJson(const {
      'profile': {
        'uid': 'friend-1',
        'displayName': 'Friend One',
        'username': 'friend_one',
        'usernameLower': 'friend_one',
        'todayCount': 12,
        'weekCount': 42,
        'totalAllTime': 420,
        'bestDay': 80,
        'streak': 6,
      },
      'dayTotals': {'2026-08-06': 12},
      'sessions': [
        {
          'id': 'live-1',
          'date': '2026-08-06T17:38:00.000',
          'reps': 12,
          'source': 'live',
          'duration': 28000000,
          'averageRepDuration': 2000000,
          'manualAdjustments': 3,
          'effortScore': 8,
          'latestHeartRate': 142.5,
          'activeCalories': 18.75,
        },
      ],
    });

    expect(activity.profile.uid, 'friend-1');
    expect(activity.profile.totalAllTime, 420);
    expect(activity.dayTotals['2026-08-06'], 12);
    expect(activity.sessions.single.reps, 12);
    expect(activity.sessions.single.source, WorkoutSource.live);
    expect(activity.sessions.single.repsByHand, 3);
  });

  Glados(any.sessions).test(
    'how hard or long a set was stays with whoever did it',
    (sessions) {
      final everything = [
        for (final session in sessions)
          session.copyWith(
            effortScore: () => 9,
            latestHeartRate: () => 151,
            activeCalories: () => 11,
            editedAt: DateTime.utc(2026, 12, 24),
            isInHealth: true,
          ),
      ];

      final seen = FriendActivity.fromJson({
        'profile': const {'uid': 'maya', 'username': 'maya'},
        'sessions': [for (final session in everything) session.toJson()],
      }).sessions;

      for (final (index, session) in seen.indexed) {
        final whole = everything[index];
        expect(
          session,
          WorkoutSession(
            id: whole.id,
            date: whole.date,
            reps: whole.reps,
            source: whole.source,
            manualAdjustments: whole.manualAdjustments,
          ),
        );
      }
      expect(seen, hasLength(everything.length));
    },
  );
}
