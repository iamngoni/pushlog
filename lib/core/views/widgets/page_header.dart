//
//  pushlog
//  page_header.dart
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
import 'package:pushlog/core/views/widgets/square_button.dart';
import 'package:pushlog/l10n/l10n.dart';

/// Back, and where you are.
class PageHeader extends StatelessWidget {
  const PageHeader({
    this.title,
    this.trailing,
    this.onBack,
    this.isStep = false,
    super.key,
  });

  final String? title;
  final Widget? trailing;

  /// Defaults to leaving the page.
  final VoidCallback? onBack;

  /// Greys a title that only counts steps. The page's own title says more.
  final bool isStep;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppLayout.header),
      child: Row(
        children: [
          SquareButton(
            icon: AppIcons.left,
            label: context.l10n.back,
            onPressed: onBack ?? () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                title ?? '',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: isStep
                    ? AppType.meta(theme.ink2)
                    : AppType.section(theme.ink),
              ),
            ),
          ),
          // Balances the back button so the title sits in the middle.
          trailing ?? const SizedBox(width: AppLayout.minTapTarget),
        ],
      ),
    );
  }
}
