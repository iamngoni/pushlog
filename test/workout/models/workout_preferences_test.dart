//
//  pushlog
//  workout_preferences_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/24.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:convert';

import 'package:glados/glados.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';

import '../../support/generators.dart';

void main() {
  WorkoutPreferences saved(WorkoutPreferences settings) =>
      WorkoutPreferences.fromJson(
        jsonDecode(jsonEncode(settings.toJson())) as Map<String, dynamic>,
      );

  /// What someone can change on its own.
  final choices = [
    for (final name in WorkoutPreferences.names)
      if (!WorkoutPreferences.reminderTime.contains(name)) [name],
    WorkoutPreferences.reminderTime,
  ];

  /// [settings] with only [names] as they are in [wanted].
  WorkoutPreferences changing(
    WorkoutPreferences settings,
    Iterable<String> names, {
    required WorkoutPreferences to,
  }) => WorkoutPreferences.fromJson({
    ...settings.toJson(),
    for (final name in names) name: to.toJson()[name],
  });

  WorkoutPreferences values(WorkoutPreferences settings) =>
      settings.copyWith(changedAt: const {});

  Glados(any.settings).test('nothing is lost by saving them', (settings) {
    expect(saved(settings), settings);
  });

  Glados(any.settings).test('every one of them has a name', (settings) {
    expect(
      WorkoutPreferences.names.toSet(),
      containsAll(settings.toJson().keys.where((name) => name != 'changedAt')),
    );
  });

  test('say nothing of when they changed if nobody knows', () {
    expect(const WorkoutPreferences().toJson(), isNot(contains('changedAt')));
  });

  Glados3(any.settings, any.settings, any.moment).test(
    'only what was changed counts as changed, and as later than it was',
    (last, wanted, at) {
      final chosen = wanted.chosenOver(last, at: at);

      expect(values(chosen), values(wanted));
      for (final choice in choices) {
        final isSame = choice.every(
          (name) =>
              jsonEncode(last.toJson()[name]) ==
              jsonEncode(wanted.toJson()[name]),
        );
        for (final name in choice) {
          final before = last.changedAt[name];
          final after = chosen.changedAt[name];
          if (isSame) {
            expect(after, before, reason: name);
          } else {
            expect(after!.isUtc, isTrue);
            expect(before?.isBefore(after), isNot(isFalse), reason: name);
            expect(after, chosen.changedAt[choice.first]);
          }
        }
      }
      expect(saved(chosen), chosen);
    },
  );

  // Nobody should lose a plan because they moved a reminder elsewhere.
  Glados3(
    any.settings,
    any.combine2(any.settings, any.settings, (a, b) => (phone: a, tablet: b)),
    any.combine3(
      any.listWithLength(choices.length, any.choose([true, false])),
      any.moment,
      any.moment,
      (isOnPhone, phone, tablet) =>
          (isOnPhone: isOnPhone, phone: phone, tablet: tablet),
    ),
  ).test('what is changed on one phone and on another is all kept', (
    before,
    wanted,
    when,
  ) {
    final onPhone = <String>[];
    final onTablet = <String>[];
    for (final (index, choice) in choices.indexed) {
      (when.isOnPhone[index] ? onPhone : onTablet).addAll(choice);
    }
    final phone = changing(
      before,
      onPhone,
      to: wanted.phone,
    ).chosenOver(before, at: when.phone);
    final tablet = changing(
      before,
      onTablet,
      to: wanted.tablet,
    ).chosenOver(before, at: when.tablet);

    final everything = changing(
      changing(before, onPhone, to: wanted.phone),
      onTablet,
      to: wanted.tablet,
    );
    for (final isLaterSave in [true, false]) {
      final together = phone.mergeWith(tablet, isLaterSave: isLaterSave);
      expect(values(together), values(everything));
      expect(tablet.mergeWith(phone, isLaterSave: !isLaterSave), together);
      expect(together.mergeWith(tablet, isLaterSave: true), together);
      expect(together.mergeWith(phone, isLaterSave: true), together);
    }
  });

  Glados2(any.settings, any.moment).test(
    'starting over is later than anything before it',
    (before, at) {
      final now = DateTime.utc(2030);
      final cleared = WorkoutPreferences.startingOver(at: now);

      expect(values(cleared), const WorkoutPreferences());
      expect(before.mergeWith(cleared, isLaterSave: true), cleared);
      expect(cleared.mergeWith(before, isLaterSave: false), cleared);
      expect(saved(cleared), cleared);
    },
  );
}
