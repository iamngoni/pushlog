//
//  pushlog
//  set_clock.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

/// Times a set, leaving out the time it was paused.
///
/// Works from the moments it was started and stopped rather than by adding
/// up ticks. Ticks stop when the phone goes to the background, and the set
/// does not.
class SetClock {
  DateTime? _startedAt;
  DateTime? _pausedAt;
  Duration _paused = Duration.zero;

  DateTime? get startedAt => _startedAt;

  bool get isPaused => _pausedAt != null;

  void start(DateTime now) {
    _startedAt = now;
    _pausedAt = null;
    _paused = Duration.zero;
  }

  void pause(DateTime now) {
    if (_startedAt == null) return;
    _pausedAt ??= now;
  }

  void resume(DateTime now) {
    final since = _pausedAt;
    if (since == null) return;
    _paused += now.difference(since);
    _pausedAt = null;
  }

  Duration elapsed(DateTime now) {
    final started = _startedAt;
    if (started == null) return Duration.zero;
    final time = (_pausedAt ?? now).difference(started) - _paused;
    return time.isNegative ? Duration.zero : time;
  }
}
