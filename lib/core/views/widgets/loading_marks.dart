//
//  pushlog
//  loading_marks.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/views/widgets/loading_marks_painter.dart';
import 'package:pushlog/l10n/l10n.dart';

/// Shown while something is on its way: a set of reps rising and falling.
class LoadingMarks extends StatefulWidget {
  const LoadingMarks({this.color, super.key});

  /// Defaults to the colour of a rep still to go. Lime would say these had
  /// been done.
  final Color? color;

  @override
  State<LoadingMarks> createState() => _LoadingMarksState();
}

class _LoadingMarksState extends State<LoadingMarks>
    with SingleTickerProviderStateMixin {
  late final AnimationController wave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      wave.value = 0.3;
    } else if (!wave.isAnimating) {
      wave.repeat().ignore();
    }
  }

  @override
  void dispose() {
    wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loading,
      liveRegion: true,
      child: CustomPaint(
        size: const Size(76, 34),
        painter: LoadingMarksPainter(
          wave: wave,
          color: widget.color ?? AppTheme.of(context).slotMark,
        ),
      ),
    );
  }
}
