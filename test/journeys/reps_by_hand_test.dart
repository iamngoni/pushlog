//
//  pushlog
//  reps_by_hand_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/views/widgets/pushlog_page.dart';
import 'package:pushlog/today/views/widgets/slide_handle.dart';
import 'package:pushlog/workout/models/data/workout_session.dart';

import '../support/demo.dart';
import '../support/fonts.dart';
import '../support/journey.dart';
import '../support/page_tester.dart';

void main() {
  setUpAll(loadFonts);

  /// Slides the handle until the button offers this many reps.
  Future<void> slideTo(Journey app, int reps) async {
    final tester = app.tester;
    final hold = await tester.startGesture(
      tester.getCenter(find.byType(SlideHandle)),
    );
    await hold.moveBy(const Offset(20, 0));
    await tester.pump();
    for (var step = 0; step < 90; step++) {
      if (find.text('Log $reps reps').evaluate().isNotEmpty) break;
      await hold.moveBy(const Offset(4, 0));
      await tester.pump();
    }
    await hold.up();
    await tester.rest();
    app.sees('Log $reps reps');
  }

  Color pageColour(WidgetTester tester) =>
      AppTheme.of(tester.element(find.byType(SlideHandle))).background;

  testWidgets('sliding adds reps, and undo takes them away again', (
    tester,
  ) async {
    final app = await Journey.begin(
      tester,
      training: Demo.workout(todays: Demo.partOfToday),
    );
    app
      ..sees('32')
      ..sees('10 to go in set 3');
    expect(pageColour(tester), AppTheme.light.background);

    await slideTo(app, 4);
    app
      ..sees('Adding 4 by hand')
      ..sees('6 left after this')
      ..sees('36');
    expect(app.repsToday, 32, reason: 'nothing is saved until it is pressed');

    await app.press('Log 4 reps');
    app
      ..sees('4 reps added')
      ..sees('6 to go today')
      ..sees('6 to go in set 3');
    expect(app.repsToday, 36);
    expect(app.setsToday.last.source, WorkoutSource.manual);

    await app.press('Undo');
    app
      ..sees('32')
      ..sees('10 to go in set 3');
    expect(app.repsToday, 32);
  });

  testWidgets('cancel leaves everything as it was', (tester) async {
    final app = await Journey.begin(
      tester,
      training: Demo.workout(todays: Demo.partOfToday),
    );
    await slideTo(app, 7);
    await app.press('Cancel');
    app
      ..sees('32')
      ..sees('10 to go in set 3')
      ..sees('Count set 3');
    expect(app.repsToday, 32);
  });

  testWidgets('the last reps finish the day, and more can follow', (
    tester,
  ) async {
    final app = await Journey.begin(
      tester,
      training: Demo.workout(todays: Demo.partOfToday),
    );
    await slideTo(app, 10);
    app.sees('Finishes the day');
    await app.press('Log 10 reps');
    app
      ..sees('42')
      ..sees('Done for today')
      ..sees('That’s today finished');
    final page = tester.element(find.text('Done for today'));
    expect(AppTheme.of(page).background, AppTheme.finished.background);

    await app.press('Extra reps');
    app
      ..sees('That makes')
      ..sees('52 today');
    await app.press('Add 10 reps');
    app
      ..sees('10 reps added')
      ..sees('52');
    expect(app.repsToday, 52);
  });

  testWidgets('a rest day asks for nothing and takes what it is given', (
    tester,
  ) async {
    final app = await Journey.begin(
      tester,
      training: Demo.workout(days: Demo.otherDays),
    );
    app
      ..sees('Rest')
      ..sees('Nothing to make up today');
    await app.press('Add extra reps');
    await app.press('Add 10 reps');
    app.sees('10 extra reps today');
    expect(app.repsToday, 10);
  });

  testWidgets('without signal reps stay on the phone and go up later', (
    tester,
  ) async {
    final app = await Journey.begin(
      tester,
      training: Demo.workout(todays: Demo.partOfToday),
    );
    app.server.isReachable = false;
    await slideTo(app, 4);
    await app.press('Log 4 reps');
    app.sees('36');
    expect(app.repsToday, 32);

    // Closed on the train and opened again, still without signal.
    await app.open();
    app.sees('36');

    app.server.isReachable = true;
    await app.press('You');
    await app.press('Back up now');
    expect(app.repsToday, 36);
  });

  testWidgets('slow signal does not keep anyone from their training', (
    tester,
  ) async {
    final app = await Journey.begin(
      tester,
      training: Demo.workout(todays: Demo.partOfToday),
    );
    final slow = app.server.holding = Completer<void>();
    await app.open();
    app.sees('32');
    await slideTo(app, 4);
    await app.press('Log 4 reps');
    app.sees('36');
    expect(app.repsToday, 32);

    slow.complete();
    await tester.rest();
    app.sees('36');
    expect(app.repsToday, 36);
  });

  testWidgets('a day under the tabs keeps each one its own colour', (
    tester,
  ) async {
    final app = await Journey.begin(
      tester,
      training: Demo.workout(todays: Demo.allOfToday),
    );
    Color shown() => AppTheme.of(
      tester.element(find.byType(PushlogPage).first),
    ).background;
    expect(shown(), AppTheme.finished.background);
    await app.press('History');
    expect(shown(), AppTheme.light.background);
    await app.press('Today');
    expect(shown(), AppTheme.finished.background);
  });
}
