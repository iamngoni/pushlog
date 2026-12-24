//
//  pushlog
//  rep_mark.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pushlog/workout/models/data/rep_kind.dart';

part 'rep_mark.freezed.dart';

/// One rep, and as much as is known about it.
///
/// Depth is a percentage of a full push-up, measured by how much larger the
/// face gets as it nears the phone. A rep has to pass [shallowest] to count
/// at all, so a measured rep is never below it.
///
/// Anything not measured says so through its [kind] rather than borrowing a
/// plausible depth. The screen draws those reps flat for the same reason.
@freezed
abstract class RepMark with _$RepMark {
  const factory RepMark({
    required RepKind kind,

    /// [shallowest] to [deepest], or null when it was not measured.
    int? depth,

    /// Tenths of a second from the start of the rep to the top again.
    int? tenths,
  }) = _RepMark;

  const RepMark._();

  factory RepMark.measured({required int depth, Duration? time}) => RepMark(
    kind: RepKind.measured,
    depth: depth.clamp(shallowest, deepest),
    tenths: time == null ? null : (time.inMilliseconds / 100).round(),
  );

  /// Reads a pair back. Anything malformed becomes a rep added by hand, so
  /// one bad number can never cost someone the rest of the session.
  factory RepMark.fromPair(Object? pair) {
    if (pair is! List || pair.length != 2) return byHand;
    final [depth, tenths] = pair;
    if (depth is! num || depth < shallowest || depth > deepest) return byHand;
    final time = tenths is num && tenths > 0 ? tenths.toInt() : null;
    return RepMark(
      kind: RepKind.measured,
      depth: depth.toInt(),
      tenths: time?.clamp(1, longestTenths),
    );
  }

  static const int shallowest = 45;
  static const int deepest = 100;

  /// An hour. The server refuses anything longer.
  static const int longestTenths = 36000;

  static const RepMark counted = RepMark(kind: RepKind.counted);
  static const RepMark byHand = RepMark(kind: RepKind.byHand);
  static const RepMark toGo = RepMark(kind: RepKind.toGo);

  bool get isMeasured => kind == RepKind.measured && depth != null;

  Duration? get time =>
      tenths == null ? null : Duration(milliseconds: tenths! * 100);

  /// Two numbers, `[depth, tenths]`, because a long history holds tens of
  /// thousands of these. A depth of 0 means it was never measured.
  List<int> toPair() => [
    if (isMeasured) depth!.clamp(shallowest, deepest) else 0,
    (tenths ?? 0).clamp(0, longestTenths),
  ];
}
