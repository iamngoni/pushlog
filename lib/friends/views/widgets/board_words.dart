//
//  pushlog
//  board_words.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:pushlog/friends/models/race.dart';
import 'package:pushlog/friends/models/race_standing.dart';
import 'package:pushlog/l10n/l10n.dart';

/// How the board says who is where.
extension BoardWords on Race {
  /// `12 reps to catch maya`
  String chase(AppLocalizations l10n) {
    final name = rival?.label ?? '';
    return switch (standing) {
      RaceStanding.alone || RaceStanding.notStarted => l10n.boardNobody,
      RaceStanding.behind => l10n.boardCatch(gap, name),
      RaceStanding.level => l10n.boardLevel(name),
      RaceStanding.ahead => l10n.boardLead(name, gap),
    };
  }

  /// `samtrains leads the week`
  String weekLeader(AppLocalizations l10n) {
    final best = runners.first.scoreFor(period);
    if (best == 0) return l10n.weekNobody;
    final leaders = runners.where((one) => one.scoreFor(period) == best);
    if (leaders.length > 1) return l10n.weekTied;
    return leaders.single.isMe
        ? l10n.weekLedByYou
        : l10n.weekLedBy(leaders.single.label);
  }
}
