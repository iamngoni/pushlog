//
//  pushlog
//  choice_sheet.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/press_feedback.dart';
import 'package:pushlog/core/views/widgets/pushlog_sheet.dart';

/// Picks one of a few things, each with room to say what it means.
class ChoiceSheet<T> extends StatelessWidget {
  const ChoiceSheet({
    required this.title,
    required this.options,
    required this.chosen,
    this.help,
    super.key,
  });

  final String title;
  final String? help;
  final List<({T value, String label, String? detail})> options;
  final T? chosen;

  /// The new choice, or null when the sheet was put away.
  static Future<T?> ask<T>(
    BuildContext context, {
    required String title,
    required List<({T value, String label, String? detail})> options,
    required T? chosen,
    String? help,
  }) => PushlogSheet.show<T>(
    context,
    builder: (_) => ChoiceSheet<T>(
      title: title,
      help: help,
      options: options,
      chosen: chosen,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final about = help;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppLayout.side,
        6,
        AppLayout.side,
        12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: AppType.number(38, color: theme.ink)),
          ),
          if (about != null) ...[
            const SizedBox(height: 3),
            Text(about, style: AppType.body(theme.ink2)),
          ],
          const SizedBox(height: 12),
          for (final (index, option) in options.indexed)
            PressFeedback(
              onTap: () => Navigator.of(context).pop(option.value),
              scale: 0.99,
              selected: option.value == chosen,
              semanticLabel: [option.label, ?option.detail].join('. '),
              child: Container(
                constraints: const BoxConstraints(minHeight: 58),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  border: index == options.length - 1
                      ? null
                      : Border(bottom: BorderSide(color: theme.line)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            option.label,
                            style: AppType.row(
                              theme.ink,
                              weight: FontWeight.w600,
                            ),
                          ),
                          if (option.detail != null)
                            Text(
                              option.detail!,
                              style: AppType.detail(theme.ink2),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    SizedBox.square(
                      dimension: 22,
                      child: option.value == chosen
                          ? Icon(AppIcons.check, size: 22, color: theme.ink)
                          : null,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
