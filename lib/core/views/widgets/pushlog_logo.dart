import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/views/widgets/pushlog_logo_painter.dart';

/// The Pushlog mark: a tick with two reps standing in it.
///
/// Drawn, not shown from a picture: the art runs to the picture's edges, and
/// phones that shrink it leave a thin line along them.
class PushlogLogo extends StatelessWidget {
  const PushlogLogo({this.height = 24, this.color, super.key});

  final double height;

  /// Defaults to the page's ink. Lime is for reps.
  final Color? color;

  // Nothing is read out for it: the name is always written beside it.
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(height * PushlogLogoPainter.box.aspectRatio, height),
      painter: PushlogLogoPainter(color ?? AppTheme.of(context).ink),
    );
  }
}
