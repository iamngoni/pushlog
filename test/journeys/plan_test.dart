//
//  pushlog
//  plan_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter_test/flutter_test.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/training/models/training_plan.dart';

import '../support/demo.dart';
import '../support/fonts.dart';
import '../support/journey.dart';
import '../support/page_tester.dart';

void main() {
  setUpAll(loadFonts);

  Future<Journey> openPlan(WidgetTester tester, {TrainingPlan? plan}) async {
    final app = await Journey.begin(
      tester,
      training: Demo.workout(todays: Demo.partOfToday, plan: plan),
    );
    await app.press('Week 3 of 12');
    return app;
  }

  /// `Wed`, from 1 for Monday.
  String nameOf(int weekday) => formatWeekday(DateTime(2026, 1, 4 + weekday));

  testWidgets('new days change this week and leave the past alone', (
    tester,
  ) async {
    final app = await openPlan(tester);
    final before = app.settings.trainingPlan!;
    final lastMonday = addDays(mondayOf(Demo.today), -7);
    final lastWeek = [
      for (var day = 0; day < 7; day++)
        before.sessionFor(addDays(lastMonday, day)).totalReps,
    ];
    await app.press('Days');

    final free = [
      for (var day = 1; day <= 7; day++)
        if (!Demo.trainingDays.contains(day)) day,
    ];
    // Three is the least anyone starts with here, and five is the most.
    await app.press(nameOf(free[0]));
    await app.press(nameOf(free[1]));
    app.sees('5 days a week');
    await app.press(nameOf(free[2]));
    app
      ..sees('Five is the most. Rest is part of it.')
      ..sees('5 days a week');
    await app.press('Save these days');

    final after = app.settings.trainingPlan!;
    expect(
      after.profile.preferredWeekdays,
      [...Demo.trainingDays, free[0], free[1]]..sort(),
    );
    expect(
      [
        for (var day = 0; day < 7; day++)
          after.sessionFor(addDays(lastMonday, day)).totalReps,
      ],
      lastWeek,
    );
  });

  testWidgets('fewer than two days cannot be saved', (tester) async {
    final app = await openPlan(tester);
    await app.press('Days');
    for (final day in Demo.trainingDays.take(2)) {
      await app.press(nameOf(day));
    }
    app.sees('Pick at least two days');
    await app.press('Save these days');
    app.sees('Which days suit you?');
    expect(
      app.settings.trainingPlan!.profile.preferredWeekdays,
      Demo.trainingDays,
    );
  });

  testWidgets('a target, a goal and a length of their own', (tester) async {
    final app = await openPlan(tester);
    await app.press('Target');
    app.sees('Aim for 46');
    await app.pressIcon('One more');
    await app.pressIcon('One more');
    await app.press('Aim for 48');
    expect(app.settings.trainingPlan!.profile.targetMaxReps, 48);

    await app.press('Goal');
    await app.press('My own target');
    app.sees('How many do you want to do in a row?');
    await app.pressIcon('One fewer');
    await app.press('Aim for 47');
    final plan = app.settings.trainingPlan!;
    expect(plan.profile.goal, TrainingGoal.custom);
    expect(plan.profile.targetMaxReps, 47);

    await app.press('Length');
    await app.press('8 weeks');
    expect(app.settings.trainingPlan!.profile.durationWeeks, 8);
    await app.goBack();
    app.sees('Week 3 of 8');
  });

  testWidgets('a new plan takes over, and the reps stay', (tester) async {
    final app = await openPlan(tester);
    final sets = app.server.snapshot!.sessions.length;
    await app.press('Start a new plan');
    app.sees('1 of 3');
    // Back out of the first step is back to the plan.
    await app.goBack();
    app.sees('Your plan');

    await app.press('Start a new plan');
    await tester.tap(find.textContaining('is my best'));
    await tester.rest();
    app.sees('2 of 3');
    await app.swipeBack();
    app.sees('1 of 3');
    await tester.tap(find.textContaining('is my best'));
    await tester.rest();
    await app.press('Show my plan');
    app.sees('This replaces your current plan. Your reps and history stay.');
    await tester.tap(find.textContaining('Start today with'));
    await tester.rest();

    expect(isSameDay(app.settings.trainingPlan!.startDate, Demo.today), isTrue);
    expect(app.server.snapshot!.sessions, hasLength(sets));
    await app.goBack();
    app.sees('Week 1 of 12');
  });

  testWidgets('coming off their knees starts from full push-ups', (
    tester,
  ) async {
    final app = await openPlan(tester, plan: Demo.plan(isOnKnees: true));
    await app.press('Move to full push-ups');
    app.sees('How many push-ups can you do in a row?');
  });

  testWidgets('a plan that has ended offers the next one', (tester) async {
    final app = await Journey.begin(
      tester,
      training: Demo.workout(
        plan: Demo.plan(start: Demo.today.subtract(const Duration(days: 90))),
      ),
    );
    app.sees('You finished your plan');
    await app.press('Your plan');
    app
      ..sees('Start a new plan')
      ..doesNotSee('Length');
    await app.goBack();
    await app.press('Make a new plan');
    app.sees('1 of 3');
  });

  testWidgets('a reminder can be moved from the You tab', (tester) async {
    final app = await openPlan(tester);
    await app.goBack();
    await app.press('You');
    expect(app.settings.reminderHour, 7);
    await tester.ensureVisible(find.textContaining('7:00'));
    await tester.rest();
    await tester.tap(find.textContaining('7:00'));
    await tester.rest();
    app.sees('What time?');
    // Rolls the hours on by two.
    await tester.drag(find.text('07'), const Offset(0, -84));
    await tester.rest();
    await tester.tap(find.textContaining('Remind me at 9'));
    await tester.rest();
    expect(app.settings.reminderHour, 9);
    expect(app.settings.reminderMinute, 0);
    expect(app.reminders.following!.reminderHour, 9);
  });
}
