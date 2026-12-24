//
//  pushlog
//  press_feedback.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_haptics.dart';
import 'package:pushlog/core/configs/app_motion.dart';

/// Makes anything a button.
///
/// The control settles slightly under a finger and comes back when it is
/// let go. There is no ripple: on a flat page a ripple is the only thing
/// moving, and it says nothing.
class PressFeedback extends StatefulWidget {
  const PressFeedback({
    required this.child,
    required this.onTap,
    this.scale = 0.97,
    this.semanticLabel,
    this.semanticHint,
    this.selected,
    this.haptic = AppHaptics.tap,
    super.key,
  });

  final Widget child;

  /// Null draws the control faded and ignores taps.
  final VoidCallback? onTap;

  final double scale;

  /// Read out instead of whatever is drawn inside.
  final String? semanticLabel;

  final String? semanticHint;
  final bool? selected;
  final VoidCallback haptic;

  @override
  State<PressFeedback> createState() => PressFeedbackState();
}

class PressFeedbackState extends State<PressFeedback> {
  final ValueNotifier<bool> pressed = ValueNotifier(false);

  bool get isEnabled => widget.onTap != null;

  void press() => pressed.value = isEnabled;

  void release() => pressed.value = false;

  void fire() {
    widget.haptic();
    widget.onTap?.call();
  }

  @override
  void dispose() {
    pressed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      enabled: isEnabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      hint: widget.semanticHint,
      excludeSemantics: widget.semanticLabel != null,
      onTap: isEnabled ? fire : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapDown: isEnabled ? (_) => press() : null,
        onTapUp: isEnabled ? (_) => release() : null,
        onTapCancel: isEnabled ? release : null,
        onTap: isEnabled ? fire : null,
        child: ValueListenableBuilder<bool>(
          valueListenable: pressed,
          builder: (context, isPressed, child) => AnimatedScale(
            scale: isPressed ? widget.scale : 1,
            duration: AppMotion.duration(context, AppMotion.instant),
            curve: AppMotion.settle,
            child: child,
          ),
          child: AnimatedOpacity(
            opacity: isEnabled ? 1 : 0.42,
            duration: AppMotion.duration(context, AppMotion.fast),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
