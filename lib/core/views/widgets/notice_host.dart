//
//  pushlog
//  notice_host.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/views/widgets/notice.dart';
import 'package:pushlog/core/views/widgets/notice_card.dart';
import 'package:pushlog/core/views/widgets/notice_data.dart';

/// Brings a notice in, keeps it for as long as it takes to read, and takes
/// it away.
class NoticeHost extends StatefulWidget {
  const NoticeHost({super.key});

  @override
  State<NoticeHost> createState() => _NoticeHostState();
}

class _NoticeHostState extends State<NoticeHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController entrance;
  late final CurvedAnimation position;

  /// Kept while the message leaves, after [Notice.current] is cleared.
  final ValueNotifier<NoticeData?> shown = ValueNotifier(null);

  Timer? timer;

  @override
  void initState() {
    super.initState();
    entrance = AnimationController(
      vsync: this,
      duration: AppMotion.slow,
      reverseDuration: AppMotion.fast,
    );
    position = CurvedAnimation(
      parent: entrance,
      curve: AppMotion.enter,
      reverseCurve: AppMotion.exit,
    );
    Notice.current.addListener(follow);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    entrance
      ..duration = AppMotion.duration(context, AppMotion.slow)
      ..reverseDuration = AppMotion.duration(context, AppMotion.fast);
    follow();
  }

  @override
  void dispose() {
    Notice.current.removeListener(follow);
    timer?.cancel();
    position.dispose();
    entrance.dispose();
    shown.dispose();
    Notice.forget();
    super.dispose();
  }

  void follow() {
    final next = Notice.current.value;
    if (next == null) {
      unawaited(leave());
      return;
    }
    if (identical(next, shown.value)) return;
    shown.value = next;
    unawaited(entrance.forward(from: 0));
    timer?.cancel();
    timer = Timer(next.duration, () {
      if (identical(Notice.current.value, next)) Notice.dismiss();
    });
  }

  Future<void> leave() async {
    timer?.cancel();
    await entrance.reverse();
    if (mounted && Notice.current.value == null) Notice.remove();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.paddingOf(context).top + 6,
      left: 12,
      right: 12,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppLayout.maxWidth),
          child: FadeTransition(
            opacity: position,
            child: SlideTransition(
              position: position.drive(
                Tween(begin: const Offset(0, -0.35), end: Offset.zero),
              ),
              child: ValueListenableBuilder<NoticeData?>(
                valueListenable: shown,
                builder: (context, data, _) => data == null
                    ? const SizedBox.shrink()
                    : Dismissible(
                        key: ObjectKey(data),
                        direction: DismissDirection.up,
                        onDismissed: (_) => Notice.dismiss(),
                        child: NoticeCard(data: data),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
