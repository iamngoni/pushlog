//
//  pushlog
//  pushlog_tab_bar.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/press_feedback.dart';
import 'package:pushlog/core/views/widgets/pushlog_tab.dart';
import 'package:pushlog/l10n/l10n.dart';

/// The four places in the app.
///
/// The one you are on is solid, darker and heavier. That is three ways of
/// saying it, so it survives being seen without colour.
class PushlogTabBar extends StatelessWidget {
  const PushlogTabBar({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final PushlogTab selected;
  final ValueChanged<PushlogTab> onSelected;

  String labelOf(PushlogTab tab, AppLocalizations l10n) => switch (tab) {
    PushlogTab.today => l10n.tabToday,
    PushlogTab.history => l10n.tabHistory,
    PushlogTab.friends => l10n.tabFriends,
    PushlogTab.you => l10n.tabYou,
  };

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    return AnimatedContainer(
      duration: AppMotion.duration(context, AppMotion.deliberate),
      decoration: BoxDecoration(
        color: theme.background,
        border: Border(top: BorderSide(color: theme.line)),
      ),
      child: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.maxWidth),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                12,
                0,
                12,
                AppLayout.bottomInset(context, least: 0, into: 17),
              ),
              child: Row(
                children: [
                  for (final tab in PushlogTab.values)
                    Expanded(
                      child: PressFeedback(
                        onTap: () => onSelected(tab),
                        selected: tab == selected,
                        semanticLabel: labelOf(tab, context.l10n),
                        child: SizedBox(
                          height: AppLayout.tabBar,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                tab == selected ? tab.selectedIcon : tab.icon,
                                size: 25,
                                color: tab == selected ? theme.ink : theme.ink3,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                labelOf(tab, context.l10n),
                                maxLines: 1,
                                // The bar cannot grow, and the label is
                                // already under an icon that says the same.
                                textScaler: MediaQuery.textScalerOf(
                                  context,
                                ).clamp(maxScaleFactor: 1.15),
                                style: AppType.tab(
                                  tab == selected ? theme.ink : theme.ink3,
                                  selected: tab == selected,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
