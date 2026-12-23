//
//  pushlog
//  notice_card.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/material.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/notice.dart';
import 'package:pushlog/core/views/widgets/notice_data.dart';
import 'package:pushlog/core/views/widgets/notice_tone.dart';
import 'package:pushlog/core/views/widgets/press_feedback.dart';

/// A notice as it is drawn: a solid block in the opposite of the page
/// colour, so it separates from whatever is under it without a shadow.
class NoticeCard extends StatelessWidget {
  const NoticeCard({required this.data, super.key});

  final NoticeData data;

  @override
  Widget build(BuildContext context) {
    // Read from the phone rather than the page: on a lime page the block
    // still has to be dark.
    final theme = AppTheme.of(context);
    final paper = theme.onAct;
    final isProblem = data.tone == NoticeTone.problem;

    return Semantics(
      liveRegion: true,
      container: true,
      child: Material(
        type: MaterialType.transparency,
        child: GestureDetector(
          onTap: Notice.dismiss,
          child: Container(
            constraints: const BoxConstraints(minHeight: 60),
            padding: const EdgeInsets.fromLTRB(18, 10, 8, 10),
            decoration: BoxDecoration(
              color: theme.act,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                if (isProblem) ...[
                  Icon(AppIcons.problem, size: 22, color: paper),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data.message, style: AppType.value(paper)),
                      if (data.detail != null)
                        Text(
                          data.detail!,
                          style: AppType.detail(paper.withValues(alpha: 0.78)),
                        ),
                    ],
                  ),
                ),
                if (data.hasAction)
                  PressFeedback(
                    onTap: () {
                      Notice.dismiss();
                      data.onAction?.call();
                    },
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 64,
                        minHeight: AppLayout.minTapTarget,
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        data.actionLabel!,
                        style: AppType.value(paper).copyWith(
                          decoration: TextDecoration.underline,
                          decorationColor: paper,
                          decorationThickness: 1.6,
                        ),
                      ),
                    ),
                  )
                else
                  const SizedBox(width: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
