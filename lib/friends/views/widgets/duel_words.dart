//
//  pushlog
//  duel_words.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:pushlog/friends/models/week_duel.dart';
import 'package:pushlog/l10n/l10n.dart';

/// How a week between two people is put into words.
extension DuelWords on WeekDuel {
  /// `maya leads the week, 3 days to 2`
  String headline(String name, AppLocalizations l10n) {
    if (!hasStarted) return l10n.duelNobody;
    if (theirs > mine) return l10n.duelBehind(name, theirs, mine);
    if (mine > theirs) return l10n.duelAhead(mine, theirs);
    return l10n.duelLevel(mine);
  }

  /// What today could still change, if anything.
  String? prospect(AppLocalizations l10n) {
    if (!hasStarted) return l10n.boardNobody;
    if (isTodayMine) return l10n.duelTodayYours;
    final next = swing;
    if (next == null) return null;
    return next.isAhead
        ? l10n.duelSwingAhead(next.reps)
        : l10n.duelSwingLevel(next.reps);
  }
}
