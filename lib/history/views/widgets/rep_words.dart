//
//  pushlog
//  rep_words.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/workout/models/data/rep_kind.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// `Rep 37: 70% deep, 2.9 s`, or as much of that as is known.
String repWords(RepMark mark, int number, AppLocalizations l10n) {
  final depth = mark.depth;
  if (!mark.isMeasured || depth == null) {
    return mark.kind == RepKind.counted
        ? l10n.dayRepCounted(number)
        : l10n.dayRepByHand(number);
  }
  final time = mark.time;
  return time == null
      ? l10n.dayRepPickedNoTime(number, depth)
      : l10n.dayRepPicked(number, depth, formatSeconds(time));
}
