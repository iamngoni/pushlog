//
//  pushlog
//  pushlog_switch.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_haptics.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_motion.dart';
import 'package:pushlog/core/configs/app_theme.dart';

/// On or off.
class PushlogSwitch extends StatelessWidget {
  const PushlogSwitch({
    required this.isOn,
    required this.onChanged,
    this.label,
    super.key,
  });

  final bool isOn;

  /// Null while a change is being saved.
  final ValueChanged<bool>? onChanged;

  /// What is being switched, for a screen reader. Left out where the words
  /// beside it are read along with it.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final change = onChanged;

    void toggle() {
      AppHaptics.tick();
      change?.call(!isOn);
    }

    return Semantics(
      container: true,
      label: label,
      toggled: isOn,
      enabled: change != null,
      onTap: change == null ? null : toggle,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: change == null ? null : toggle,
        child: SizedBox(
          width: 52,
          height: AppLayout.minTapTarget,
          child: Center(
            child: AnimatedContainer(
              duration: AppMotion.duration(context, AppMotion.fast),
              curve: AppMotion.settle,
              width: 52,
              height: 32,
              padding: const EdgeInsets.all(3),
              alignment: isOn
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              decoration: BoxDecoration(
                color: isOn ? theme.act : theme.slotMark,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: isOn ? theme.onAct : theme.background,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
