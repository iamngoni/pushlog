//
//  pushlog
//  race_words.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:pushlog/friends/models/race.dart';
import 'package:pushlog/friends/models/race_standing.dart';
import 'package:pushlog/l10n/l10n.dart';

/// Puts a race into a sentence.
extension RaceWords on Race {
  /// `Maya is 12 ahead`
  String headline(AppLocalizations l10n) {
    final name = rival?.label ?? '';
    return switch (standing) {
      RaceStanding.alone => l10n.raceAlone,
      RaceStanding.notStarted => l10n.raceNobodyYet,
      RaceStanding.behind => l10n.raceAhead(name, gap),
      RaceStanding.level => l10n.raceLevel(name),
      RaceStanding.ahead => l10n.raceLeading(gap, name),
    };
  }

  /// `Maya would be 6 ahead`, while reps are being added but not saved.
  String headlineIf(AppLocalizations l10n) {
    final name = rival?.label ?? '';
    return switch (standing) {
      RaceStanding.alone || RaceStanding.notStarted => headline(l10n),
      RaceStanding.behind => l10n.raceWouldBeAhead(name, gap),
      RaceStanding.level => l10n.raceWouldBeLevel(name),
      RaceStanding.ahead => l10n.raceWouldLead(gap, name),
    };
  }

  /// `2 behind Maya`, for the end of a finished day.
  String summary(AppLocalizations l10n) {
    final name = rival?.label ?? '';
    return switch (standing) {
      RaceStanding.alone => l10n.raceAlone,
      RaceStanding.notStarted => l10n.raceNobodyYet,
      RaceStanding.behind => l10n.doneBehind(gap, name),
      RaceStanding.level => l10n.doneLevel(name),
      RaceStanding.ahead => l10n.doneAhead(gap, name),
    };
  }

  /// `2nd of 4`
  String place(AppLocalizations l10n) =>
      l10n.raceRank(ordinalOf(rank, l10n), runners.length);

  static String ordinalOf(int number, AppLocalizations l10n) {
    final isTeen = number % 100 >= 11 && number % 100 <= 13;
    final form = isTeen
        ? 'other'
        : switch (number % 10) {
            1 => 'one',
            2 => 'two',
            3 => 'few',
            _ => 'other',
          };
    return l10n.ordinal(form, number);
  }
}
