import 'package:flutter/material.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/button_size.dart';
import 'package:pushlog/core/views/widgets/button_tone.dart';
import 'package:pushlog/core/views/widgets/press_feedback.dart';

/// The app's button. Always says in words what it does.
class PushlogButton extends StatelessWidget {
  const PushlogButton({
    required this.label,
    required this.onPressed,
    this.tone = ButtonTone.main,
    this.size = ButtonSize.large,
    this.icon,
    this.leading,
    this.isBusy = false,
    this.expand = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final ButtonTone tone;
  final ButtonSize size;
  final IconData? icon;

  /// A mark that has to keep its own colours, such as Google's. Drawn in
  /// place of [icon].
  final Widget? leading;

  /// Swaps the icon for a spinner and stops taking taps.
  final bool isBusy;

  /// False lets the button shrink to its label.
  final bool expand;

  ({Color fill, Color ink}) coloursOf(AppTheme theme) => switch (tone) {
    ButtonTone.main => (fill: theme.act, ink: theme.onAct),
    ButtonTone.quiet => (fill: theme.slot, ink: theme.ink),
    ButtonTone.remove => (fill: theme.slot, ink: theme.red),
    ButtonTone.removeForGood => (fill: theme.redSoft, ink: theme.red),
  };

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colours = coloursOf(theme);
    final mark = isBusy
        ? SizedBox.square(
            dimension: size.icon,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: colours.ink,
            ),
          )
        : leading ??
              (icon == null
                  ? null
                  : Icon(icon, size: size.icon, color: colours.ink));

    return PressFeedback(
      onTap: isBusy ? null : onPressed,
      semanticLabel: label,
      child: Container(
        width: expand ? double.infinity : null,
        constraints: BoxConstraints(
          minHeight: size.height,
          minWidth: AppLayout.minTapTarget,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: expand || size == ButtonSize.small ? 16 : 23,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: colours.fill,
          borderRadius: BorderRadius.circular(size.radius),
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (mark != null) ...[mark, const SizedBox(width: 9)],
            Flexible(
              child: Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppType.text(
                  size.text,
                  color: colours.ink,
                  weight: FontWeight.w600,
                  height: 1.15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
