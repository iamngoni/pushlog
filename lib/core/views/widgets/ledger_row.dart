//
//  pushlog
//  ledger_row.dart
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

/// One line of a page: what it is, what it is set to, and an arrow when it
/// opens something.
class LedgerRow extends StatelessWidget {
  const LedgerRow({
    required this.label,
    this.detail,
    this.value,
    this.onTap,
    this.trailing,
    this.readsAsOne = true,
    this.labelColor,
    this.valueColor,
    this.quietLabel = false,
    this.quietValue = false,
    this.hasRule = true,
    this.minHeight = 54,
    this.semanticLabel,
    super.key,
  });

  final String label;
  final String? detail;
  final String? value;

  /// Draws an arrow and opens something.
  final VoidCallback? onTap;

  /// Drawn at the far end in place of the arrow, such as a switch.
  final Widget? trailing;

  /// Whether a screen reader takes the row and its [trailing] for one thing,
  /// which is right for one switch. When there are two controls to reach,
  /// each has to say what it is, and the words of the row are left out.
  final bool readsAsOne;

  final Color? labelColor;
  final Color? valueColor;

  /// Greys the label, on pages where the value is what you came to read.
  final bool quietLabel;

  /// Greys the value, where it is a fact rather than a setting.
  final bool quietValue;

  /// Draws a line under the row. The last row of a group goes without.
  final bool hasRule;

  final double minHeight;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final end = trailing;
    final fact = value;
    final words = ExcludeSemantics(
      excluding: !readsAsOne,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppType.row(
              labelColor ?? (quietLabel ? theme.ink2 : theme.ink),
            ),
          ),
          if (detail != null) Text(detail!, style: AppType.detail(theme.ink2)),
        ],
      ),
    );

    final row = Container(
      constraints: BoxConstraints(
        minHeight: minHeight < AppLayout.minTapTarget
            ? AppLayout.minTapTarget
            : minHeight,
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: hasRule ? Border(bottom: BorderSide(color: theme.line)) : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: fact == null
                ? words
                // The value drops under the label when large text leaves no
                // room beside it.
                : Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    children: [
                      words,
                      Text(
                        fact,
                        textAlign: TextAlign.end,
                        style: quietValue
                            ? AppType.meta(valueColor ?? theme.ink2)
                            : AppType.value(valueColor ?? theme.ink),
                      ),
                    ],
                  ),
          ),
          if (end != null) ...[
            const SizedBox(width: 10),
            end,
          ] else if (onTap != null) ...[
            const SizedBox(width: 10),
            Icon(AppIcons.right, size: 14, color: theme.ink3),
          ],
        ],
      ),
    );

    if (!readsAsOne) return row;
    if (onTap == null) return MergeSemantics(child: row);
    return PressFeedback(
      onTap: onTap,
      scale: 0.99,
      semanticLabel: semanticLabel ?? [label, ?detail, ?value].join(', '),
      child: row,
    );
  }
}
