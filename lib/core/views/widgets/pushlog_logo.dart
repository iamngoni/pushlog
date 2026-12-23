import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';

/// The Pushlog mark: a tick with two reps standing in it.
///
/// Shipped as a picture rather than the SVG beside it, because drawing the
/// vector would mean adding a package for one image and the source is
/// already several times larger than it is ever shown.
class PushlogLogo extends StatelessWidget {
  const PushlogLogo({this.height = 24, this.color, super.key});

  final double height;

  /// Defaults to the page's ink. Lime is for reps.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/brand/Pushlog-logo.png',
      height: height,
      fit: BoxFit.contain,
      color: color ?? AppTheme.of(context).ink,
      // The name is always written beside it.
      excludeFromSemantics: true,
    );
  }
}
