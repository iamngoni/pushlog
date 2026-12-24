//
//  pushlog
//  hold_to_start.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:pushlog/live/models/hold_step.dart';

/// Starts a session once someone has held still at the top for long enough.
///
/// Their hands are on the floor by then, so there is nothing to tap. The
/// ring on the screen is [progress]. It empties the moment they move, and a
/// large enough move means the top was measured in the wrong place.
class HoldToStart {
  HoldToStart({
    this.holdFor = const Duration(milliseconds: 2200),
    this.drift = 0.1,
  });

  final Duration holdFor;

  /// How far from the measured top still counts as holding still.
  final double drift;

  DateTime? _since;
  double _progress = 0;

  /// 0 to 1.
  double get progress => _progress;

  void reset() {
    _since = null;
    _progress = 0;
  }

  /// [closeness] is 1 at the measured top. [isReady] is whether the top has
  /// been measured and the face is in view, and [isFlat] whether the phone
  /// is on the floor, which counts as yes on a device that cannot tell.
  HoldStep update({
    required DateTime now,
    required bool isReady,
    required bool isFlat,
    required double? closeness,
  }) {
    if (!isReady || !isFlat || closeness == null) {
      final hadMeasured = isReady;
      reset();
      // Measured in someone's hand. The floor is further away.
      return hadMeasured && !isFlat ? HoldStep.measureAgain : HoldStep.wait;
    }
    if ((closeness - 1).abs() > drift) {
      reset();
      return HoldStep.measureAgain;
    }
    final since = _since ??= now;
    final held = now.difference(since).inMicroseconds / holdFor.inMicroseconds;
    _progress = held.clamp(0, 1).toDouble();
    return _progress >= 1 ? HoldStep.start : HoldStep.hold;
  }
}
