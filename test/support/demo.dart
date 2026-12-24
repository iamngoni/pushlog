//
//  pushlog
//  demo.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:pushlog/auth/models/user_profile.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/friends/models/friend_activity.dart';
import 'package:pushlog/friends/models/friend_profile.dart';
import 'package:pushlog/friends/models/friend_request.dart';
import 'package:pushlog/friends/state/friends_cubit.dart';
import 'package:pushlog/training/models/training_plan.dart';
import 'package:pushlog/weight/models/data/weight_entry.dart';
import 'package:pushlog/weight/models/data/weight_settings.dart';
import 'package:pushlog/weight/state/weight_state.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

/// A made-up person with a few months of training behind them. Nobody here
/// is real.
abstract final class Demo {
  static final DateTime now = DateTime.now();
  static final DateTime today = dateOnly(now);

  static const UserProfile me = UserProfile(
    uid: 'alex',
    email: 'alex@example.com',
    displayName: 'Alex',
    username: 'alexmoves',
    usernameLower: 'alexmoves',
    photoUrl: 'https://demo.example/alex.png',
  );

  /// Depths that start deep and get shallower, the way a real set does.
  static List<RepMark> marks(int reps, {int from = 94, int seed = 1}) {
    final random = math.Random(seed);
    return [
      for (var rep = 0; rep < reps; rep++)
        RepMark.measured(
          depth:
              (from -
                      18 * math.pow(rep / math.max(1, reps - 1), 1.7) +
                      random.nextInt(7) -
                      3)
                  .round()
                  .clamp(RepMark.shallowest, RepMark.deepest),
          time: Duration(milliseconds: 2100 + random.nextInt(900)),
        ),
    ];
  }

  static WorkoutSession camera(DateTime at, int reps, {int seed = 1}) {
    final list = marks(reps, seed: seed, from: 97 - seed % 5);
    return WorkoutSession(
      id: 'camera-${at.toIso8601String()}',
      date: at,
      reps: reps,
      source: WorkoutSource.live,
      duration: Duration(milliseconds: 2600 * reps),
      averageRepDuration: const Duration(milliseconds: 2600),
      effortScore: 5 + seed % 4,
      latestHeartRate: 118 + (seed % 20).toDouble(),
      activeCalories: reps * 0.45,
      repMarks: list,
      isInHealth: true,
    );
  }

  static WorkoutSession hand(DateTime at, int reps) => WorkoutSession(
    id: 'hand-${at.toIso8601String()}',
    date: at,
    reps: reps,
    source: WorkoutSource.manual,
  );

  /// Week three of twelve, training today and every other day around it.
  static TrainingPlan plan({
    DateTime? start,
    List<int>? days,
    bool isOnKnees = false,
  }) => TrainingPlan(
    profile: TrainingProfile(
      goal: TrainingGoal.increaseMaximum,
      experience: TrainingExperience.regular,
      baselineSource: BaselineSource.recentResult,
      baselineMaxReps: 24,
      targetMaxReps: 46,
      durationWeeks: 12,
      sessionsPerWeek: 3,
      preferredWeekdays: days ?? trainingDays,
      consistencyPreference: ConsistencyPreference.weeklyPlan,
      coachingStyle: CoachingStyle.calm,
      isOnKnees: isOnKnees,
    ),
    startDate: start ?? addDays(mondayOf(today), -14),
    createdAt: start ?? addDays(mondayOf(today), -14),
  );

  /// Three days a week, and today is one of them.
  static final List<int> trainingDays = [
    for (final step in [0, 2, 4]) (today.weekday - 1 + step + 5) % 7 + 1,
  ]..sort();

  /// Three days a week, and today is not one of them.
  static final List<int> otherDays = [
    for (final step in [1, 3, 5]) (today.weekday - 1 + step) % 7 + 1,
  ]..sort();

  static DateTime at(DateTime day, int hour, int minute) =>
      DateTime(day.year, day.month, day.day, hour, minute);

  /// A time before eight this morning. When it isn't eight yet, the times are
  /// squeezed into what there has been of the day, so they are always over
  /// and always in order.
  static DateTime thisMorning(int hour, int minute) {
    if (now.hour >= 8) return at(today, hour, minute);
    return today.add(
      now.difference(today) * ((hour * 60 + minute) / (8 * 60)),
    );
  }

  static List<WorkoutSession> history({List<int>? days}) {
    final training = days ?? trainingDays;
    final sessions = <WorkoutSession>[];
    var seed = 3;
    for (var back = 80; back >= 1; back--) {
      final day = addDays(today, -back);
      if (!training.contains(day.weekday)) continue;
      seed++;
      if (seed % 9 == 0) continue;
      final each = (13 - back ~/ 14).clamp(6, 14);
      if (seed % 5 == 0) {
        sessions.add(hand(at(day, 7, 14), each * 2));
      } else {
        for (var set = 0; set < 3; set++) {
          sessions.add(
            camera(at(day, 7, 4 + set * 5), each, seed: seed * 7 + set),
          );
        }
      }
    }
    return sessions;
  }

  static WorkoutLoaded workout({
    List<WorkoutSession> todays = const [],
    TrainingPlan? plan,
    List<int>? days,
    bool isNew = false,
    WorkoutPreferences? preferences,
    PendingUndo? undo,
  }) {
    final sessions = [
      if (!isNew) ...history(days: days),
      ...todays,
    ]..sort((a, b) => b.date.compareTo(a.date));
    final totals = <String, int>{};
    for (final session in sessions) {
      final key = dayKeyOf(session.date);
      totals[key] = (totals[key] ?? 0) + session.reps;
    }
    return WorkoutLoaded(
      dayTotals: totals,
      sessions: sessions,
      preferences:
          preferences ??
          WorkoutPreferences(
            remindersEnabled: true,
            reminderHour: 7,
            streakRemindersEnabled: true,
            comebackRemindersEnabled: true,
            healthSyncEnabled: true,
            trainingPlan: plan ?? Demo.plan(days: days),
          ),
      lastSyncedAt: now.subtract(const Duration(minutes: 2)),
      pendingUndo: undo,
    );
  }

  /// Two sets by camera and a bit of the third: 32 of 42.
  static List<WorkoutSession> get partOfToday => [
    camera(thisMorning(7, 4), 14, seed: 21),
    camera(thisMorning(7, 9), 14, seed: 22),
    camera(thisMorning(7, 14), 4, seed: 23),
  ];

  static List<WorkoutSession> get allOfToday => [
    camera(thisMorning(7, 4), 14, seed: 21),
    camera(thisMorning(7, 9), 14, seed: 22),
    camera(thisMorning(7, 14), 14, seed: 23),
  ];

  static FriendProfile friend(
    String name, {
    required int today,
    required int week,
    required int total,
    int streak = 4,
    int best = 60,
  }) => FriendProfile(
    uid: name,
    label: name,
    username: name,
    todayCount: today,
    weekCount: week,
    totalAllTime: total,
    bestDay: best,
    streak: streak,
    photoUrl: 'https://demo.example/$name.png',
  );

  static const List<String> names = ['maya', 'samtrains', 'jordanpushes'];

  /// As long as a username can be.
  static const List<String> longNames = [
    'maximilian_strongarm',
    'bartholomew_mcmahon1',
    'wilhelmina_mcwilliam',
  ];

  static List<FriendProfile> board({
    int mine = 32,
    int week = 74,
    List<String> names = names,
  }) => [
    friend(names[0], today: 44, week: 118, total: 3120, streak: 8, best: 82),
    FriendProfile(
      uid: me.uid,
      label: me.username!,
      username: me.username!,
      todayCount: mine,
      weekCount: week,
      totalAllTime: 928,
      photoUrl: me.photoUrl,
      isMe: true,
    ),
    friend(names[1], today: 27, week: 96, total: 2510, streak: 5),
    friend(names[2], today: 18, week: 52, total: 1975, streak: 3),
  ];

  static FriendsState friends({
    int mine = 32,
    bool hasRequest = true,
    List<String> names = names,
    String asking = 'tendaim',
  }) => FriendsState(
    leaderboard: board(mine: mine, names: names),
    friendIds: {...names},
    incomingRequests: [
      if (hasRequest)
        FriendRequest(
          uid: 'tendai',
          username: asking,
          label: asking,
          photoUrl: 'https://demo.example/tendai.png',
          createdAt: now.subtract(const Duration(hours: 2)),
        ),
    ],
    incomingRequestIds: {if (hasRequest) 'tendai'},
  );

  /// Everyone picked the longest username they could.
  static FriendsState longNamed({int mine = 32}) => friends(
    mine: mine,
    names: longNames,
    asking: 'tendai_muchengeti_jr',
  );

  static FriendActivity get maya {
    final sessions = <WorkoutSession>[];
    for (var back = 0; back < 12; back++) {
      if (back % 4 == 3) continue;
      final day = addDays(today, -back);
      final reps = back == 0 ? 22 : 16 + (back * 5) % 9;
      sessions
        ..add(
          WorkoutSession(
            id: 'maya-$back-a',
            date: at(day, 6, 50),
            reps: reps,
            source: WorkoutSource.live,
          ),
        )
        ..add(
          WorkoutSession(
            id: 'maya-$back-b',
            date: at(day, 6, 58),
            reps: back == 0 ? 22 : reps - 2,
            source: back.isEven ? WorkoutSource.live : WorkoutSource.manual,
          ),
        );
    }
    final totals = <String, int>{};
    for (final session in sessions) {
      final key = dayKeyOf(session.date);
      totals[key] = (totals[key] ?? 0) + session.reps;
    }
    return FriendActivity(
      profile: board().first,
      dayTotals: totals,
      sessions: sessions,
    );
  }

  static WeightState weight({bool isEmpty = false}) => WeightState(
    settings: const WeightSettings(
      goal: WeightGoal.lose,
      shareProgress: true,
    ),
    entries: isEmpty
        ? const []
        : [
            for (final (weeksAgo, grams) in [
              (9, 84600),
              (8, 84400),
              (7, 84500),
              (6, 84000),
              (5, 83900),
              (4, 83700),
              (3, 83300),
              (2, 83100),
              (1, 82800),
              (0, 82400),
            ])
              WeightEntry(
                recordedOn: dayKeyOf(addDays(today, -weeksAgo * 7 - 1)),
                weightGrams: grams,
                updatedAt: '',
              ),
          ],
    board: const [
      FriendWeighIn(
        uid: 'samtrains',
        username: 'samtrains',
        goal: 'lose',
        signedChangeGrams: -900,
        weighInCount: 5,
        latestWeightGrams: 78900,
      ),
      FriendWeighIn(
        uid: 'maya',
        username: 'maya',
        goal: 'maintain',
        signedChangeGrams: 200,
        weighInCount: 4,
      ),
    ],
  );
}
