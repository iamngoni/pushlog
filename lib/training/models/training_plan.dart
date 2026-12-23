import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/training/models/best_test.dart';
import 'package:pushlog/training/models/earlier_days.dart';
import 'package:pushlog/training/models/settled_week.dart';

enum TrainingGoal {
  buildHabit,
  increaseMaximum,
  improveEndurance,
  maintainAbility,
  custom,
}

enum TrainingExperience { newToTraining, regular, experienced }

enum BaselineSource { recentResult, guidedAssessment, conservativeStart }

enum ConsistencyPreference { weeklyPlan, scheduledSessions, none }

enum CoachingStyle { calm, energetic, minimal }

enum SessionDifficulty { easy, right, hard, painful }

class TrainingProfile extends Equatable {
  const TrainingProfile({
    required this.goal,
    required this.experience,
    required this.baselineSource,
    required this.baselineMaxReps,
    required this.targetMaxReps,
    required this.durationWeeks,
    required this.sessionsPerWeek,
    required this.preferredWeekdays,
    required this.consistencyPreference,
    required this.coachingStyle,
    this.isOnKnees = false,
  });

  factory TrainingProfile.fromJson(Map<String, dynamic> json) {
    final experience = _enumFromName(
      TrainingExperience.values,
      json['experience'] as String?,
      TrainingExperience.newToTraining,
    );
    final sessionsPerWeek = _boundedInt(
      json['sessionsPerWeek'],
      minimum: 2,
      maximum: 5,
      fallback: _defaultSessionsFor(experience),
    );

    return TrainingProfile(
      goal: _enumFromName(
        TrainingGoal.values,
        json['goal'] as String?,
        TrainingGoal.buildHabit,
      ),
      experience: experience,
      baselineSource: _enumFromName(
        BaselineSource.values,
        json['baselineSource'] as String?,
        BaselineSource.recentResult,
      ),
      baselineMaxReps: _boundedInt(
        json['baselineMaxReps'],
        minimum: 1,
        maximum: 999,
        fallback: 5,
      ),
      targetMaxReps: _boundedInt(
        json['targetMaxReps'],
        minimum: 1,
        maximum: 999,
        fallback: 10,
      ),
      durationWeeks: _boundedInt(
        json['durationWeeks'],
        minimum: 4,
        maximum: 52,
        fallback: 12,
      ),
      sessionsPerWeek: sessionsPerWeek,
      preferredWeekdays: _normalizedWeekdays(
        json['preferredWeekdays'],
        sessionsPerWeek,
      ),
      consistencyPreference: _enumFromName(
        ConsistencyPreference.values,
        json['consistencyPreference'] as String?,
        ConsistencyPreference.weeklyPlan,
      ),
      coachingStyle: _enumFromName(
        CoachingStyle.values,
        json['coachingStyle'] as String?,
        CoachingStyle.calm,
      ),
      isOnKnees: json['isOnKnees'] == true,
    );
  }

  final TrainingGoal goal;
  final TrainingExperience experience;
  final BaselineSource baselineSource;
  final int baselineMaxReps;
  final int targetMaxReps;
  final int durationWeeks;
  final int sessionsPerWeek;
  final List<int> preferredWeekdays;
  final ConsistencyPreference consistencyPreference;
  final CoachingStyle coachingStyle;

  /// True while someone builds up to their first full push-up. The numbers
  /// in the plan are then push-ups from the knees.
  final bool isOnKnees;

  Map<String, dynamic> toJson() => {
    'goal': goal.name,
    'experience': experience.name,
    'baselineSource': baselineSource.name,
    'baselineMaxReps': baselineMaxReps,
    'targetMaxReps': targetMaxReps,
    'durationWeeks': durationWeeks,
    'sessionsPerWeek': sessionsPerWeek,
    'preferredWeekdays': preferredWeekdays,
    'consistencyPreference': consistencyPreference.name,
    'coachingStyle': coachingStyle.name,
    if (isOnKnees) 'isOnKnees': true,
  };

  TrainingProfile copyWith({
    TrainingGoal? goal,
    TrainingExperience? experience,
    BaselineSource? baselineSource,
    int? baselineMaxReps,
    int? targetMaxReps,
    int? durationWeeks,
    int? sessionsPerWeek,
    List<int>? preferredWeekdays,
    ConsistencyPreference? consistencyPreference,
    CoachingStyle? coachingStyle,
    bool? isOnKnees,
  }) {
    final resolvedExperience = experience ?? this.experience;
    final resolvedSessions = sessionsPerWeek ?? this.sessionsPerWeek;
    return TrainingProfile(
      goal: goal ?? this.goal,
      experience: resolvedExperience,
      baselineSource: baselineSource ?? this.baselineSource,
      baselineMaxReps: baselineMaxReps ?? this.baselineMaxReps,
      targetMaxReps: targetMaxReps ?? this.targetMaxReps,
      durationWeeks: durationWeeks ?? this.durationWeeks,
      sessionsPerWeek: resolvedSessions,
      preferredWeekdays:
          preferredWeekdays ??
          (sessionsPerWeek == null
              ? this.preferredWeekdays
              : defaultWeekdays(resolvedSessions)),
      consistencyPreference:
          consistencyPreference ?? this.consistencyPreference,
      coachingStyle: coachingStyle ?? this.coachingStyle,
      isOnKnees: isOnKnees ?? this.isOnKnees,
    );
  }

  static List<int> defaultWeekdays(int sessionsPerWeek) {
    return switch (sessionsPerWeek.clamp(2, 5)) {
      2 => const [DateTime.monday, DateTime.thursday],
      3 => const [DateTime.monday, DateTime.wednesday, DateTime.friday],
      4 => const [
        DateTime.monday,
        DateTime.tuesday,
        DateTime.thursday,
        DateTime.saturday,
      ],
      _ => const [
        DateTime.monday,
        DateTime.tuesday,
        DateTime.wednesday,
        DateTime.friday,
        DateTime.saturday,
      ],
    };
  }

  @override
  List<Object?> get props => [
    goal,
    experience,
    baselineSource,
    baselineMaxReps,
    targetMaxReps,
    durationWeeks,
    sessionsPerWeek,
    preferredWeekdays,
    consistencyPreference,
    coachingStyle,
    isOnKnees,
  ];
}

class TrainingPlan extends Equatable {
  const TrainingPlan({
    required this.profile,
    required this.startDate,
    required this.createdAt,
    this.algorithmVersion = currentAlgorithmVersion,
    this.settledWeeks = const [],
    this.base,
    this.tests = const [],
    this.earlierDays = const [],
  });

  factory TrainingPlan.fromJson(Map<String, dynamic> json) {
    final startDate = DateTime.tryParse(json['startDate'] as String? ?? '');
    final createdAt = DateTime.tryParse(json['createdAt'] as String? ?? '');
    final profile = TrainingProfile.fromJson(
      Map<String, dynamic>.from(json['profile'] as Map? ?? const {}),
    );
    return TrainingPlan(
      profile: profile,
      startDate: dateOnly(startDate ?? DateTime.now()),
      createdAt: createdAt ?? startDate ?? DateTime.now(),
      algorithmVersion: _boundedInt(
        json['algorithmVersion'],
        minimum: 1,
        maximum: currentAlgorithmVersion,
        fallback: 1,
      ),
      settledWeeks: [
        for (final week in json['settledWeeks'] as List<dynamic>? ?? const [])
          SettledWeek.fromJson(Map<String, dynamic>.from(week as Map)),
      ].take(profile.durationWeeks).toList(),
      base: json['base'] == null
          ? null
          : _boundedInt(json['base'], minimum: 1, maximum: 999, fallback: 1),
      tests: [
        for (final test in json['tests'] as List<dynamic>? ?? const [])
          BestTest.fromJson(Map<String, dynamic>.from(test as Map)),
      ],
      earlierDays: [
        for (final days in json['earlierDays'] as List<dynamic>? ?? const [])
          EarlierDays.fromJson(Map<String, dynamic>.from(days as Map)),
      ],
    );
  }

  static const int currentAlgorithmVersion = 1;

  /// A best is retested every this many weeks.
  static const int weeksBetweenTests = 4;

  final TrainingProfile profile;
  final DateTime startDate;
  final DateTime createdAt;
  final int algorithmVersion;

  /// Weeks that are fixed because the plan changed after them. Usually
  /// empty: a plan nobody has touched works everything out from the start.
  final List<SettledWeek> settledWeeks;

  /// Reps in a row to climb from after [settledWeeks]. Null means the best
  /// someone gave when they set the plan up.
  final int? base;

  /// Every retest, oldest first.
  final List<BestTest> tests;

  /// Days this plan used to ask for, oldest first. Empty when they have
  /// never been changed.
  final List<EarlierDays> earlierDays;

  DateTime get endDate =>
      addDays(startDate, profile.durationWeeks * DateTime.daysPerWeek - 1);

  bool isFinished(DateTime date) => daysBetween(endDate, date) > 0;

  bool isTrainingDay(DateTime date) {
    final day = daysBetween(startDate, date);
    if (day < 0 || day >= profile.durationWeeks * DateTime.daysPerWeek) {
      return false;
    }
    return weekdaysOn(date).contains(date.weekday);
  }

  /// The days of the week this plan asked for at the time of [date].
  List<int> weekdaysOn(DateTime date) {
    for (final days in earlierDays) {
      if (daysBetween(date, days.until) > 0) return days.weekdays;
    }
    return profile.preferredWeekdays;
  }

  int weekIndexFor(DateTime date) {
    final days = daysBetween(startDate, date);
    if (days <= 0) return 0;
    return (days ~/ DateTime.daysPerWeek).clamp(0, profile.durationWeeks - 1);
  }

  /// First day of the week at [weekIndex]. Weeks run from the day the plan
  /// began, not from Monday.
  DateTime startOfWeek(int weekIndex) =>
      addDays(startDate, weekIndex * DateTime.daysPerWeek);

  bool isTestWeek(int weekIndex) => (weekIndex + 1) % weeksBetweenTests == 0;

  /// Whether this week asks for a retest that has not happened yet.
  bool isTestDue(DateTime date) {
    final week = weekIndexFor(date);
    if (isFinished(date) || date.isBefore(startDate)) return false;
    return isTestWeek(week) &&
        !tests.any((test) => weekIndexFor(test.date) == week);
  }

  /// The next planned session after [date], or null at the end of the plan.
  PlannedSession? sessionAfter(DateTime date) {
    var day = addDays(date, 1);
    if (day.isBefore(startDate)) day = startDate;
    while (!isFinished(day)) {
      if (isTrainingDay(day)) return sessionFor(day);
      day = addDays(day, 1);
    }
    return null;
  }

  int capacityForWeek(int weekIndex) {
    final last = profile.durationWeeks - 1;
    final week = weekIndex.clamp(0, last);
    if (week < settledWeeks.length) return settledWeeks[week].capacity;

    // Climb in a straight line from the last thing known for certain. A best
    // that has already passed the target is held rather than lowered to it.
    final from = base ?? profile.baselineMaxReps;
    final fromWeek = max(0, settledWeeks.length - 1);
    final to = base == null
        ? profile.targetMaxReps
        : max(profile.targetMaxReps, from);
    if (last <= fromWeek) return max(1, settledWeeks.isEmpty ? to : from);
    final progress = (week - fromWeek) / (last - fromWeek);
    return max(1, (from + (to - from) * progress).round());
  }

  PlannedSession sessionFor(DateTime date) {
    final weekIndex = weekIndexFor(date);
    final week = weekAt(weekIndex);
    return PlannedSession(
      date: dateOnly(date),
      isTrainingDay: isTrainingDay(date),
      weekIndex: weekIndex,
      weekNumber: weekIndex + 1,
      sets: week.sets,
      repsPerSet: week.repsPerSet,
      estimatedCapacity: week.capacity,
      isAssessmentWeek: isTestWeek(weekIndex),
    );
  }

  /// What every session in the week at [weekIndex] asks for.
  SettledWeek weekAt(int weekIndex) {
    if (weekIndex < settledWeeks.length) return settledWeeks[weekIndex];
    final capacity = capacityForWeek(weekIndex);
    return SettledWeek(
      sets: _setCount(profile.experience),
      repsPerSet: min(
        max(1, capacity - 1),
        max(1, (capacity * _workingSetFraction(profile.goal)).floor()),
      ),
      capacity: capacity,
    );
  }

  /// The plan after a retest: this week stays as it is, and every week after
  /// it climbs from the new best.
  TrainingPlan withTest(BestTest test) {
    final week = weekIndexFor(test.date);
    return TrainingPlan(
      profile: profile,
      startDate: startDate,
      createdAt: createdAt,
      algorithmVersion: algorithmVersion,
      settledWeeks: _settledThrough(week),
      base: max(1, test.reps),
      tests: [
        for (final earlier in tests)
          if (weekIndexFor(earlier.date) != week) earlier,
        test,
      ],
      earlierDays: earlierDays,
    );
  }

  /// The plan with a new target, goal or set of days, from the week of [on]
  /// onwards.
  TrainingPlan withProfile(TrainingProfile next, {required DateTime on}) {
    final week = weekIndexFor(on);
    // Only a change to the numbers has anything to protect. Moving a session
    // from Monday to Tuesday leaves them all as they were.
    final keepsNumbers =
        next.goal == profile.goal &&
        next.experience == profile.experience &&
        next.baselineMaxReps == profile.baselineMaxReps &&
        next.targetMaxReps == profile.targetMaxReps &&
        next.durationWeeks == profile.durationWeeks;
    final before = _daysBefore(week, next);
    if (keepsNumbers || (week == 0 && settledWeeks.isEmpty)) {
      return copyWith(profile: next, earlierDays: before);
    }
    final settled = max(week, settledWeeks.length);
    return TrainingPlan(
      profile: next,
      startDate: startDate,
      createdAt: createdAt,
      algorithmVersion: algorithmVersion,
      settledWeeks: _settledThrough(settled - 1),
      // With no new week to settle, the last retest is still the newest
      // thing known.
      base: settled == settledWeeks.length
          ? base
          : capacityForWeek(settled - 1),
      tests: tests,
      earlierDays: before,
    );
  }

  /// What to remember of the days before [weekIndex] once [next] takes over.
  List<EarlierDays> _daysBefore(int weekIndex, TrainingProfile next) {
    final from = startOfWeek(weekIndex);
    final isSame =
        next.preferredWeekdays.length == profile.preferredWeekdays.length &&
        next.preferredWeekdays.every(profile.preferredWeekdays.contains);
    // Changed twice in a week, and only the first set of days was ever
    // trained on. In the first week not even those were.
    if (isSame ||
        weekIndex == 0 ||
        earlierDays.any((days) => daysBetween(days.until, from) <= 0)) {
      return earlierDays;
    }
    return [
      ...earlierDays,
      EarlierDays(until: from, weekdays: profile.preferredWeekdays),
    ];
  }

  List<SettledWeek> _settledThrough(int weekIndex) => [
    for (var week = 0; week <= weekIndex; week++) weekAt(week),
  ];

  Map<String, dynamic> toJson() => {
    'profile': profile.toJson(),
    'startDate': startDate.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
    'algorithmVersion': algorithmVersion,
    if (settledWeeks.isNotEmpty)
      'settledWeeks': [for (final week in settledWeeks) week.toJson()],
    if (base != null) 'base': base,
    if (tests.isNotEmpty) 'tests': [for (final test in tests) test.toJson()],
    if (earlierDays.isNotEmpty)
      'earlierDays': [for (final days in earlierDays) days.toJson()],
  };

  TrainingPlan copyWith({
    TrainingProfile? profile,
    DateTime? startDate,
    DateTime? createdAt,
    int? algorithmVersion,
    List<EarlierDays>? earlierDays,
  }) => TrainingPlan(
    profile: profile ?? this.profile,
    startDate: startDate == null ? this.startDate : dateOnly(startDate),
    createdAt: createdAt ?? this.createdAt,
    algorithmVersion: algorithmVersion ?? this.algorithmVersion,
    settledWeeks: settledWeeks,
    base: base,
    tests: tests,
    earlierDays: earlierDays ?? this.earlierDays,
  );

  @override
  List<Object?> get props => [
    profile,
    startDate,
    createdAt,
    algorithmVersion,
    settledWeeks,
    base,
    tests,
    earlierDays,
  ];
}

class PlannedSession extends Equatable {
  const PlannedSession({
    required this.date,
    required this.isTrainingDay,
    required this.weekIndex,
    required this.weekNumber,
    required this.sets,
    required this.repsPerSet,
    required this.estimatedCapacity,
    required this.isAssessmentWeek,
  });

  final DateTime date;
  final bool isTrainingDay;
  final int weekIndex;
  final int weekNumber;
  final int sets;
  final int repsPerSet;
  final int estimatedCapacity;
  final bool isAssessmentWeek;

  int get totalReps => isTrainingDay ? sets * repsPerSet : 0;

  @override
  List<Object?> get props => [
    date,
    isTrainingDay,
    weekIndex,
    weekNumber,
    sets,
    repsPerSet,
    estimatedCapacity,
    isAssessmentWeek,
  ];
}

T _enumFromName<T extends Enum>(List<T> values, String? name, T fallback) {
  return values.firstWhere(
    (value) => value.name == name,
    orElse: () => fallback,
  );
}

int _boundedInt(
  Object? value, {
  required int minimum,
  required int maximum,
  required int fallback,
}) {
  final number = value is num ? value.toInt() : fallback;
  return number.clamp(minimum, maximum);
}

int _defaultSessionsFor(TrainingExperience experience) {
  return switch (experience) {
    TrainingExperience.newToTraining => 2,
    TrainingExperience.regular => 3,
    TrainingExperience.experienced => 4,
  };
}

List<int> _normalizedWeekdays(Object? raw, int sessionsPerWeek) {
  final weekdays =
      (raw as List<dynamic>? ?? const [])
          .whereType<num>()
          .map((value) => value.toInt())
          .where(
            (value) => value >= DateTime.monday && value <= DateTime.sunday,
          )
          .toSet()
          .toList()
        ..sort();

  if (weekdays.length != sessionsPerWeek) {
    return TrainingProfile.defaultWeekdays(sessionsPerWeek);
  }
  return weekdays;
}

int _setCount(TrainingExperience experience) {
  return switch (experience) {
    TrainingExperience.newToTraining => 2,
    TrainingExperience.regular => 3,
    TrainingExperience.experienced => 3,
  };
}

double _workingSetFraction(TrainingGoal goal) {
  return switch (goal) {
    TrainingGoal.buildHabit => 0.40,
    TrainingGoal.increaseMaximum => 0.50,
    TrainingGoal.improveEndurance => 0.55,
    TrainingGoal.maintainAbility => 0.45,
    TrainingGoal.custom => 0.50,
  };
}
