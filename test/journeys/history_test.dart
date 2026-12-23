//
//  pushlog
//  history_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter_test/flutter_test.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/history/views/widgets/day_row.dart';
import 'package:pushlog/history/views/widgets/day_set_lane.dart';

import '../support/demo.dart';
import '../support/fonts.dart';
import '../support/journey.dart';
import '../support/page_tester.dart';

void main() {
  setUpAll(loadFonts);

  Future<Journey> openToday(WidgetTester tester) async {
    final app = await Journey.begin(
      tester,
      training: Demo.workout(todays: Demo.partOfToday),
    );
    await app.press('History');
    await tester.tap(find.byType(DayRow).first);
    await tester.rest();
    return app;
  }

  Future<void> pickSet(WidgetTester tester, int number) async {
    await tester.tap(find.byType(DaySetLane).at(number - 1));
    await tester.rest();
  }

  testWidgets('a count put right in History is right everywhere', (
    tester,
  ) async {
    final app = await openToday(tester);
    app.sees('Fix set 3');
    await pickSet(tester, 1);
    await app.press('Fix set 1');
    app
      ..sees('How many did you do?')
      ..sees('Save 14 reps');
    await app.pressIcon('One fewer');
    await app.pressIcon('One fewer');
    await app.press('Save 12 reps');
    expect(app.setsToday.first.reps, 12);
    expect(app.setsToday.first.editedAt, isNotNull);
    expect(app.repsToday, 30);

    await app.swipeBack();
    await app.press('Today');
    app
      ..sees('30')
      ..sees('12 to go in set 3');
  });

  testWidgets('deleting asks first, and the last set takes the day with it', (
    tester,
  ) async {
    final app = await openToday(tester);
    await app.press('Delete set 3');
    app.sees('Delete set 3?');
    await app.press('Cancel');
    expect(app.repsToday, 32);

    for (final (number, left) in const [(3, 28), (2, 14), (1, 0)]) {
      await app.press('Delete set $number');
      await app.press('Delete set $number');
      expect(app.repsToday, left);
    }
    // The day is empty, so the page about it has closed.
    app.doesNotSee('Delete set 1');
    expect(app.server.snapshot!.deletedSessionIds, hasLength(3));
    await app.press('Today');
    app.sees('Start with set 1');
  });

  testWidgets('the months go back to the first one and no further', (
    tester,
  ) async {
    final app = await openToday(tester);
    await app.swipeBack();
    final days = [
      for (final set in app.server.snapshot!.sessions) set.date,
      app.server.snapshot!.preferences.trainingPlan!.startDate,
    ]..sort();
    final first = days.first;
    final now = DateTime.now();
    final months = (now.year - first.year) * 12 + now.month - first.month;
    expect(months, greaterThan(0));
    for (var back = 1; back <= months; back++) {
      await app.pressIcon('Previous month');
      app.sees(
        formatMonth(DateTime(now.year, now.month - back), now: now),
      );
    }
    // Nothing behind this one, so the button does nothing.
    await app.pressIcon('Previous month');
    app.sees(formatMonth(DateTime(first.year, first.month), now: now));
    await app.pressIcon('Next month');
    app.sees(
      formatMonth(DateTime(now.year, now.month - months + 1), now: now),
    );
  });

  testWidgets('a set logged on another phone is there after a restart', (
    tester,
  ) async {
    final app = await openToday(tester);
    final here = app.server.snapshot!;
    final elsewhere = Demo.hand(Demo.thisMorning(7, 30), 6);
    app.server.snapshot = here.copyWith(
      sessions: [elsewhere, ...here.sessions],
      dayTotals: {...here.dayTotals, dayKeyOf(Demo.today): 38},
    );
    await app.open();
    app.sees('38');
    await app.press('History');
    await tester.tap(find.byType(DayRow).first);
    await tester.rest();
    app.sees('Fix set 4');
  });
}
