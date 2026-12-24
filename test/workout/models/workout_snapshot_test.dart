import 'package:glados/glados.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';
import 'package:pushlog/workout/models/data/workout_snapshot.dart';

import '../../support/generators.dart';

void main() {
  group('WorkoutSnapshot', () {
    test('round trips live session effort and watch metrics', () {
      final session = WorkoutSession(
        id: 'effort-session',
        date: DateTime(2026, 8, 28, 12),
        reps: 25,
        source: WorkoutSource.live,
        effortScore: 8,
        latestHeartRate: 142.5,
        activeCalories: 18.75,
      );

      final restored = WorkoutSession.fromJson(session.toJson());

      expect(restored, session);
      expect(restored.effortScore, 8);
      expect(restored.latestHeartRate, 142.5);
      expect(restored.activeCalories, 18.75);
    });

    test('round trips engagement reminder preferences', () {
      const preferences = WorkoutPreferences(
        remindersEnabled: true,
        streakRemindersEnabled: true,
        comebackRemindersEnabled: true,
      );

      final restored = WorkoutSnapshot.fromJson({
        'preferences': preferences.toJson(),
      }).preferences;

      expect(restored.streakRemindersEnabled, isTrue);
      expect(restored.comebackRemindersEnabled, isTrue);
      expect(restored.remoteNotificationsEnabled, isTrue);
    });

    test('normalizes day totals from sessions', () {
      final snapshot = WorkoutSnapshot(
        dayTotals: const {
          '2026-05-28': 99,
          '2026-05-29': 1,
        },
        sessions: [
          WorkoutSession(
            id: 'manual-a',
            date: DateTime(2026, 5, 29, 8),
            reps: 10,
            source: WorkoutSource.manual,
          ),
          WorkoutSession(
            id: 'live-a',
            date: DateTime(2026, 5, 29, 18),
            reps: 5,
            source: WorkoutSource.live,
          ),
        ],
      );

      final normalized = snapshot.normalized();

      expect(normalized.dayTotals, {'2026-05-29': 15});
      expect(normalized.sessions.map((session) => session.id), [
        'live-a',
        'manual-a',
      ]);
    });

    test('mergeWith unions sessions and rebuilds day totals', () {
      final local = WorkoutSnapshot(
        updatedAt: DateTime(2026, 5, 30, 12),
        sessions: [
          WorkoutSession(
            id: 'local-new',
            date: DateTime(2026, 5, 30, 12),
            reps: 7,
            source: WorkoutSource.manual,
          ),
          WorkoutSession(
            id: 'shared',
            date: DateTime(2026, 5, 29, 10),
            reps: 4,
            source: WorkoutSource.manual,
          ),
        ],
      );
      final remote = WorkoutSnapshot(
        updatedAt: DateTime(2026, 5, 30, 9),
        lastSyncedAt: DateTime(2026, 5, 30, 9),
        sessions: [
          WorkoutSession(
            id: 'remote-old',
            date: DateTime(2026, 5, 28, 7),
            reps: 12,
            source: WorkoutSource.live,
          ),
          WorkoutSession(
            id: 'shared',
            date: DateTime(2026, 5, 29, 10),
            reps: 4,
            source: WorkoutSource.manual,
          ),
        ],
      );

      final merged = local.mergeWith(remote);

      expect(merged.sessions.map((session) => session.id), [
        'local-new',
        'shared',
        'remote-old',
      ]);
      expect(merged.dayTotals, {
        '2026-05-30': 7,
        '2026-05-29': 4,
        '2026-05-28': 12,
      });
      expect(merged.updatedAt, DateTime(2026, 5, 30, 12));
      expect(merged.lastSyncedAt, DateTime(2026, 5, 30, 9));
    });

    test('fromJson normalizes stale totals when sessions exist', () {
      final snapshot = WorkoutSnapshot.fromJson(const {
        'dayTotals': {
          '2026-05-29': 99,
          '2026-05-30': 1,
        },
        'sessions': [
          {
            'id': 'session-a',
            'date': '2026-05-30T09:00:00.000',
            'reps': 8,
            'source': 'manual',
          },
        ],
      });

      expect(snapshot.dayTotals, {'2026-05-30': 8});
    });

    test('fromJson preserves legacy day totals without sessions', () {
      final snapshot = WorkoutSnapshot.fromJson(const {
        'dayTotals': {
          '2026-05-29': 20,
          '2026-05-30': 30,
        },
      });

      expect(snapshot.dayTotals, {
        '2026-05-29': 20,
        '2026-05-30': 30,
      });
      expect(snapshot.sessions, isEmpty);
    });

    test('a set deleted on one phone does not come back from the other', () {
      final session = WorkoutSession(
        id: 'mistake',
        date: DateTime(2026, 12, 22, 7),
        reps: 50,
        source: WorkoutSource.manual,
      );
      const phone = WorkoutSnapshot(deletedSessionIds: ['mistake']);
      final tablet = WorkoutSnapshot(sessions: [session]).normalized();

      expect(phone.mergeWith(tablet).sessions, isEmpty);
      expect(tablet.mergeWith(phone).sessions, isEmpty);
      expect(tablet.mergeWith(phone).dayTotals, isEmpty);
    });

    test('clearing the history clears it everywhere, up to that moment', () {
      WorkoutSession at(int day) => WorkoutSession(
        id: 'day-$day',
        date: DateTime(2026, 12, day, 7),
        reps: 10,
        source: WorkoutSource.manual,
      );
      final cleared = WorkoutSnapshot(
        historyClearedAt: DateTime(2026, 12, 20),
      );
      final other = WorkoutSnapshot(
        sessions: [at(18), at(21)],
      ).normalized();

      expect(
        other.mergeWith(cleared).sessions.map((session) => session.id),
        ['day-21'],
      );
      expect(cleared.isEmpty, isFalse);
    });

    Glados(any.snapshot).test('nothing is lost by saving it', (snapshot) {
      expect(WorkoutSnapshot.fromJson(snapshot.toJson()), snapshot);
    });

    Glados(any.snapshot).test('merging with itself changes nothing', (phone) {
      expect(phone.mergeWith(phone), phone);
    });

    // What two phones agree on, whatever each has been told.
    ({
      Map<String, int> totals,
      Set<WorkoutSession> sets,
      Set<String> gone,
      WorkoutPreferences settings,
    })
    agreed(WorkoutSnapshot snapshot) => (
      totals: snapshot.dayTotals,
      sets: snapshot.sessions.toSet(),
      gone: snapshot.deletedSessionIds.toSet(),
      settings: snapshot.preferences,
    );

    void expectSame(WorkoutSnapshot a, WorkoutSnapshot b) {
      expect(agreed(a).totals, agreed(b).totals);
      expect(agreed(a).sets, agreed(b).sets);
      expect(agreed(a).gone, agreed(b).gone);
      expect(agreed(a).settings, agreed(b).settings);
      expect(a.historyClearedAt, b.historyClearedAt);
    }

    Glados(any.snapshot).test('one with nothing on it has no say', (phone) {
      // Not even when it was the last to save.
      final untouched = WorkoutSnapshot(updatedAt: DateTime(2030));
      expect(untouched.isEmpty, isTrue);
      expectSame(phone.mergeWith(untouched), phone);
      expectSame(untouched.mergeWith(phone), phone);
    });

    Glados2(any.snapshot, any.snapshot).test(
      'two phones end up the same, whichever syncs first',
      (phone, tablet) {
        expectSame(phone.mergeWith(tablet), tablet.mergeWith(phone));
      },
    );

    Glados2(any.snapshot, any.snapshot).test(
      'syncing again changes nothing',
      (phone, tablet) {
        final once = phone.mergeWith(tablet);
        expect(once.mergeWith(tablet), once);
        expect(once.mergeWith(phone), once);
      },
    );

    Glados3(any.snapshot, any.snapshot, any.snapshot).test(
      'the order three phones sync in does not matter',
      (phone, tablet, web) {
        expectSame(
          phone.mergeWith(tablet).mergeWith(web),
          phone.mergeWith(web.mergeWith(tablet)),
        );
      },
    );

    Glados2(any.snapshot, any.snapshot).test(
      'each setting is the one chosen last, whoever saved last',
      (phone, tablet) {
        final kept = phone.mergeWith(tablet).preferences;
        for (final name in WorkoutPreferences.names) {
          final mine = phone.preferences.changedAt[name];
          final theirs = tablet.preferences.changedAt[name];
          final from =
              theirs == null || (mine != null && !mine.isBefore(theirs))
              ? phone.preferences
              : tablet.preferences;
          expect(kept.toJson()[name], from.toJson()[name], reason: name);
          expect(kept.changedAt[name], from.changedAt[name], reason: name);
        }
      },
    );

    Glados2(any.olderSnapshot, any.olderSnapshot).test(
      'anything from before that was noted is from the last save',
      (earlier, other) {
        final later = other.copyWith(
          updatedAt: () => earlier.updatedAt!.add(const Duration(minutes: 1)),
        );
        final reps = {
          for (final set in earlier.sessions) set.id: set.reps,
          for (final set in later.sessions) set.id: set.reps,
        };
        for (final merged in [
          earlier.mergeWith(later),
          later.mergeWith(earlier),
        ]) {
          expect({for (final set in merged.sessions) set.id: set.reps}, reps);
          expect(merged.preferences, later.preferences);
        }
      },
    );

    Glados2(any.olderSnapshot, any.olderSnapshot).test(
      'unless this phone never got to send its own',
      (synced, other) {
        if (synced.isEmpty) return;
        final mine = synced.copyWith(
          lastSyncedAt: synced.updatedAt!.subtract(const Duration(minutes: 1)),
        );
        final merged = mine.mergeWith(other);
        expect(
          {for (final set in merged.sessions) set.id: set.reps},
          {
            for (final set in other.sessions) set.id: set.reps,
            for (final set in mine.sessions) set.id: set.reps,
          },
        );
        expect(merged.preferences, mine.preferences);
      },
    );

    test('an app that cannot say when never undoes one that can', () {
      final day = DateTime(2026, 12, 20, 7);
      WorkoutSnapshot copy(int reps, {DateTime? changed}) => WorkoutSnapshot(
        sessions: [
          WorkoutSession(
            id: 'set',
            date: day,
            reps: reps,
            source: WorkoutSource.manual,
            editedAt: changed,
          ),
        ],
        preferences: WorkoutPreferences(
          healthSyncEnabled: changed != null,
          changedAt: {'healthSyncEnabled': ?changed},
        ),
        updatedAt: changed ?? DateTime(2027),
      ).normalized();
      final known = copy(12, changed: DateTime.utc(2026, 12, 21));
      final older = copy(15);

      for (final merged in [known.mergeWith(older), older.mergeWith(known)]) {
        expect(merged.sessions.single.reps, 12);
        expect(merged.preferences.healthSyncEnabled, isTrue);
      }
    });

    Glados2(any.snapshot, any.snapshot).test(
      'only what was deleted or cleared is missing, and it stays missing',
      (phone, tablet) {
        final merged = phone.mergeWith(tablet);
        final kept = {for (final session in merged.sessions) session.id};
        final gone = {...phone.deletedSessionIds, ...tablet.deletedSessionIds};
        final cleared = merged.historyClearedAt;
        for (final session in [...phone.sessions, ...tablet.sessions]) {
          final isGone =
              gone.contains(session.id) ||
              (cleared != null && !session.date.isAfter(cleared));
          expect(kept.contains(session.id), !isGone);
        }
        expect(
          merged.dayTotals.values.fold<int>(0, (total, reps) => total + reps),
          merged.sessions.fold<int>(0, (total, set) => total + set.reps),
        );
      },
    );
  });
}
