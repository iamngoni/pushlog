//
//  pushlog
//  weight_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/weight/models/data/weight_settings.dart';

import '../support/demo.dart';
import '../support/fonts.dart';
import '../support/journey.dart';
import '../support/page_tester.dart';

void main() {
  setUpAll(loadFonts);

  final today = dayKeyOf(Demo.today);

  Future<Journey> openWeight(
    WidgetTester tester, {
    Map<String, int> weighIns = const {},
  }) async {
    final app = await Journey.begin(
      tester,
      training: Demo.workout(todays: Demo.partOfToday),
      prepare: (server) => server.weighIns.addAll(weighIns),
    );
    await app.press('History');
    await app.press(
      weighIns.isEmpty ? 'Log your weight' : 'Weight and training',
    );
    return app;
  }

  Future<void> type(Journey app, String weight) async {
    await app.tester.enterText(find.byType(TextField), weight);
    await app.tester.rest();
  }

  testWidgets('the first weigh-in, typed', (tester) async {
    final app = await openWeight(tester);
    app.sees('No weigh-ins yet');
    await app.press('Log weight');
    app.sees('Friends can’t see your weight');
    await app.press('Type it');

    for (final wrong in const ['804', '0.2', '']) {
      await type(app, wrong);
      await app.press('Save');
      expect(app.server.weighIns, isEmpty);
    }

    // A comma is a decimal point to half the world.
    await type(app, '80,4');
    await app.press('Save 80.4 kg');
    app
      ..sees('80.4')
      ..sees('First weigh-in');
    expect(app.server.weighIns, {today: 80400});
  });

  testWidgets('weighing in twice in a day keeps the last one', (tester) async {
    final app = await openWeight(tester, weighIns: {today: 80400});
    await app.press('Log weight');
    app.sees('Save 80.4 kg');
    await app.press('Type it');
    await type(app, '79.9');
    await app.press('Use the ruler');
    await app.press('Save 79.9 kg');
    expect(app.server.weighIns, {today: 79900});
  });

  testWidgets('a weigh-in without signal goes up later', (tester) async {
    final app = await openWeight(tester);
    app.server.isReachable = false;
    await app.press('Log weight');
    await app.press('Type it');
    await type(app, '72.5');
    await app.press('Save 72.5 kg');
    app.sees('72.5');
    expect(app.server.weighIns, isEmpty);

    app.server.isReachable = true;
    await app.open();
    expect(app.server.weighIns, {today: 72500});
  });

  testWidgets('what friends see, the goal and the unit are kept', (
    tester,
  ) async {
    final app = await openWeight(tester, weighIns: {today: 80400});
    await app.press('Goal');
    await app.press('Gain');
    await app.press('Friends see');
    await app.press('Change and my weight');
    await app.press('Unit');
    await app.press('Pounds');
    app
      ..sees('Gain')
      ..sees('Change and my weight')
      ..sees('177.3');
    expect(
      app.server.weightSettings,
      const WeightSettings(
        unit: WeightUnit.lb,
        goal: WeightGoal.gain,
        shareProgress: true,
        shareLatestWeight: true,
      ),
    );

    await app.press('Log weight');
    app
      ..sees('Friends you share with will see this number')
      ..sees('Save 177.3 lb');
    await app.swipeBack();

    // Back to nothing at all, with one choice.
    await app.press('Friends see');
    await app.press('Nothing');
    expect(app.server.weightSettings.shareProgress, isFalse);
    expect(app.server.weightSettings.shareLatestWeight, isFalse);
  });
}
