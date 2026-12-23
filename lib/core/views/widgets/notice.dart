//
//  pushlog
//  notice.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_haptics.dart';
import 'package:pushlog/core/views/widgets/notice_data.dart';
import 'package:pushlog/core/views/widgets/notice_host.dart';
import 'package:pushlog/core/views/widgets/notice_tone.dart';

/// Short messages at the top of the screen.
///
/// The top, because the bottom is where the buttons are and where a thumb
/// is resting between sets. One shows at a time; a newer one replaces it.
abstract final class Notice {
  static final ValueNotifier<NoticeData?> current = ValueNotifier(null);

  static OverlayEntry? _entry;

  static void show(
    BuildContext context,
    String message, {
    String? detail,
    String? actionLabel,
    VoidCallback? onAction,
  }) => _present(
    context,
    NoticeData(
      message: message,
      detail: detail,
      actionLabel: actionLabel,
      onAction: onAction,
    ),
  );

  /// Something did not work. Always say what to do about it.
  static void problem(
    BuildContext context,
    String message, {
    String? detail,
    String? actionLabel,
    VoidCallback? onAction,
  }) => _present(
    context,
    NoticeData(
      message: message,
      detail: detail,
      tone: NoticeTone.problem,
      actionLabel: actionLabel,
      onAction: onAction,
    ),
  );

  static void dismiss() => current.value = null;

  static void _present(BuildContext context, NoticeData data) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    data.tone == NoticeTone.problem ? AppHaptics.warn() : AppHaptics.commit();
    current.value = data;
    if (_entry != null) return;
    _entry = OverlayEntry(builder: (_) => const NoticeHost());
    overlay.insert(_entry!);
  }

  /// Takes the empty host out of the overlay once its message has gone.
  static void remove() {
    _entry?.remove();
    _entry = null;
  }

  /// The overlay can be torn down underneath a message, by signing out for
  /// one. Without this the next message would wait for a host that no longer
  /// exists.
  static void forget() {
    _entry = null;
    current.value = null;
  }
}
