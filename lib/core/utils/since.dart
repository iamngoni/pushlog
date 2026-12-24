//
//  pushlog
//  since.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/l10n/l10n.dart';

/// How long ago something happened, as someone would say it: `Just now`,
/// `2 minutes ago`, `Today, 7:24`, `12 June, 7:24`.
String formatSince(BuildContext context, DateTime time, {DateTime? now}) {
  final l10n = context.l10n;
  final at = time.toLocal();
  final today = now ?? DateTime.now();
  final minutes = today.difference(at).inMinutes;
  if (minutes < 1) return l10n.justNow;
  if (minutes < 60) return l10n.minutesAgo(minutes);
  final day = switch (daysBetween(at, today)) {
    0 => l10n.today,
    1 => l10n.yesterday,
    _ => formatShortDay(at),
  };
  return l10n.dayAtTime(day, formatClock(context, at));
}
