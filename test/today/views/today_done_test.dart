//
//  pushlog
//  today_done_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/today/models/day_outlook.dart';
import 'package:pushlog/today/views/widgets/today_done.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';
import 'package:pushlog/workout/state/workout/workout_bloc.dart';

import '../../support/demo.dart';

void main() {
  final day = DateTime(2026, 12, 23);
  final plan = Demo.plan(start: day, days: const [1, 2, 3, 4, 5, 6, 7]);
  final session = plan.sessionFor(day);

  /// The day with one set at each of these [times], each a minute long.
  Future<void> show(WidgetTester tester, List<DateTime> times) async {
    final reps = (session.totalReps / times.length).ceil();
    final sessions = [
      for (final (index, time) in times.indexed)
        WorkoutSession(
          id: '$index',
          date: time,
          reps: reps,
          source: WorkoutSource.live,
          duration: const Duration(minutes: 1),
        ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SingleChildScrollView(
          child: TodayDone(
            maxHeight: 200,
            outlook: DayOutlook.of(
              WorkoutLoaded(
                dayTotals: {'2026-12-23': reps * times.length},
                sessions: sessions,
                preferences: WorkoutPreferences(trainingPlan: plan),
              ),
              day,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('sets done in one go say how long they took', (tester) async {
    await show(tester, [
      for (var set = 0; set < session.sets; set++)
        DateTime(2026, 12, 23, 7, 5 * set),
    ]);
    expect(
      find.text(
        '${session.sets} sets in ${5 * (session.sets - 1) + 1} minutes. '
        'Extra reps still count.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('sets fitted in around the day say when', (tester) async {
    await show(tester, [
      for (var set = 0; set < session.sets; set++)
        DateTime(2026, 12, 23, 7 + 3 * set),
    ]);
    expect(
      find.text(
        '${session.sets} sets between 6:59 AM and '
        '${7 + 3 * (session.sets - 1) - 12}:00 PM. Extra reps still count.',
      ),
      findsOneWidget,
    );
  });
}
