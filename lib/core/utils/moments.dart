//
//  pushlog
//  moments.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

/// [at], or just after [last] when that is later still.
///
/// Two phones rarely agree on the time. Something changed on one of them
/// with [last] on screen came after it, whatever its own clock says, and has
/// to count as newer when the two are brought together.
DateTime momentAfter(DateTime? last, {required DateTime at}) =>
    last == null || at.isAfter(last)
    ? at
    : last.add(const Duration(milliseconds: 1));

/// Whether [mine] came after [theirs], or null when nobody can tell. One that
/// is known came after one that is not: before 1.3.0 none of them were noted.
bool? isLater(DateTime? mine, DateTime? theirs) {
  if (mine == null && theirs == null) return null;
  if (theirs == null) return true;
  if (mine == null) return false;
  return mine.isAtSameMomentAs(theirs) ? null : mine.isAfter(theirs);
}
