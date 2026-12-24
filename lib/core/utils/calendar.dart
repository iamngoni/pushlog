//
//  pushlog
//  calendar.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

/// Days as people count them.
///
/// Adding `Duration(days: 1)` adds 24 hours, which lands on the wrong day
/// twice a year wherever the clocks change. These step by calendar day.
library;

/// Midnight at the start of [date].
DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

/// The day [days] after [date], or before it when negative.
DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

/// Whole days from [from] to [to]. Negative when [to] is earlier.
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// The Monday of the week [date] falls in.
DateTime mondayOf(DateTime date) => addDays(date, 1 - date.weekday);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// `2026-08-28`, the form days are stored under.
String dayKeyOf(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
