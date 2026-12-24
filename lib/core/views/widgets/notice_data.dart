//
//  pushlog
//  notice_data.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/views/widgets/notice_tone.dart';

part 'notice_data.freezed.dart';

/// One message for the top of the screen.
@freezed
abstract class NoticeData with _$NoticeData {
  const factory NoticeData({
    /// A short sentence without a full stop.
    required String message,

    /// What happens next, or what to do about it.
    String? detail,
    @Default(NoticeTone.plain) NoticeTone tone,
    String? actionLabel,
    VoidCallback? onAction,
  }) = _NoticeData;

  const NoticeData._();

  bool get hasAction => actionLabel != null && onAction != null;

  /// A message with something to tap, or a problem to read, stays longer.
  Duration get duration => hasAction || tone == NoticeTone.problem
      ? AppMotion.noticeLong
      : AppMotion.noticeShort;
}
