//
//  pushlog
//  format.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pushlog/l10n/l10n.dart';

/// `2,310`
String formatCount(num value) => NumberFormat.decimalPattern().format(value);

/// `0:19`, `12:05`, `1:02:03`
String formatStopwatch(Duration time) {
  final seconds = time.inSeconds.clamp(0, 359999);
  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  final rest = (seconds % 60).toString().padLeft(2, '0');
  if (hours == 0) return '$minutes:$rest';
  return '$hours:${minutes.toString().padLeft(2, '0')}:$rest';
}

/// `3.1`
String formatSeconds(Duration time) =>
    (time.inMilliseconds / 1000).toStringAsFixed(1);

/// `Friday 28 August`
String formatDay(DateTime date) => DateFormat('EEEE d MMMM').format(date);

/// `Fri 28 Aug`, where the whole of it does not fit.
String formatDayBrief(DateTime date) => DateFormat('EEE d MMM').format(date);

/// `Friday`
String formatDayName(DateTime date) => DateFormat('EEEE').format(date);

/// `Fri`
String formatWeekday(DateTime date) => DateFormat('EEE').format(date);

/// `Wed 26`
String formatDayShort(DateTime date) => DateFormat('EEE d').format(date);

/// `August`, or `August 2025` once that is not this year.
String formatMonth(DateTime month, {required DateTime now}) =>
    DateFormat(month.year == now.year ? 'MMMM' : 'MMMM yyyy').format(month);

/// `29 Jun`
String formatDate(DateTime date) => DateFormat('d MMM').format(date);

/// `1 November`
String formatShortDay(DateTime date) => DateFormat('d MMMM').format(date);

/// The time as the phone is set to show it: `7:24` or `7:24 AM`.
String formatClock(BuildContext context, DateTime time) =>
    TimeOfDay.fromDateTime(time).format(context);

/// `13 minutes`, `1 h 5 min`. For how long something took, not for a clock.
String formatLength(Duration time, AppLocalizations l10n) {
  final minutes = (time.inSeconds / 60).round();
  if (minutes < 1) return l10n.lessThanAMinute;
  if (minutes < 60) return l10n.minutes(minutes);
  return l10n.hoursAndMinutes(minutes ~/ 60, minutes % 60);
}

/// `9 min 12 s`, for a stretch short enough that the seconds matter.
String formatExactLength(Duration time, AppLocalizations l10n) {
  if (time.inMinutes >= 60) return formatLength(time, l10n);
  if (time.inMinutes == 0) return l10n.secondsLong('${time.inSeconds}');
  return l10n.minutesAndSeconds(time.inMinutes, time.inSeconds % 60);
}
