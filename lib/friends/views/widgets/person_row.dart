//
//  pushlog
//  person_row.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/text_width.dart';
import 'package:pushlog/core/views/widgets/portrait.dart';
import 'package:pushlog/core/views/widgets/shrinking_text.dart';

/// Someone, and what can be done about them.
class PersonRow extends StatelessWidget {
  const PersonRow({
    required this.name,
    required this.actions,
    this.photoUrl,
    this.hasRule = true,
    super.key,
  });

  final String name;
  final String? photoUrl;
  final List<Widget> actions;
  final bool hasRule;

  /// Roughly what a button takes at the usual text size, with the space
  /// before it.
  static const double perAction = 100;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final style = AppType.row(theme.ink, weight: FontWeight.w600);
    final needed =
        Portrait.usualSize +
        12 +
        textWidth(context, name, style) +
        MediaQuery.textScalerOf(context).scale(perAction) * actions.length;
    final person = Row(
      children: [
        Portrait(
          initials: name.isEmpty ? '' : name.substring(0, 1),
          photoUrl: photoUrl,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ShrinkingText(name, style: style),
        ),
      ],
    );
    final buttons = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: actions,
    );
    return Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: hasRule ? Border(bottom: BorderSide(color: theme.line)) : null,
      ),
      child: LayoutBuilder(
        builder: (context, room) => room.maxWidth < needed
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  person,
                  const SizedBox(height: 8),
                  Align(alignment: Alignment.centerRight, child: buttons),
                ],
              )
            : Row(
                children: [
                  Expanded(child: person),
                  const SizedBox(width: 12),
                  buttons,
                ],
              ),
      ),
    );
  }
}
