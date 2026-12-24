//
//  pushlog
//  page_body.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_layout.dart';

/// A page that scrolls only when it has to.
///
/// With room to spare, [footer] rests at the bottom of the screen. Without
/// it, on a small phone or with large text, it follows the content.
class PageBody extends StatelessWidget {
  const PageBody({
    required this.children,
    this.footer,
    this.top = 0,
    this.bottom = 16,
    this.footerGap = 20,
    this.controller,
    super.key,
  });

  final List<Widget> children;
  final Widget? footer;
  final double top;
  final double bottom;

  /// The least there is between the content and [footer].
  final double footerGap;

  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final end = footer;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        controller: controller,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          AppLayout.side,
          top,
          AppLayout.side,
          bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(0, constraints.maxHeight - top - bottom),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
              if (end != null)
                Padding(
                  padding: EdgeInsets.only(top: footerGap),
                  child: end,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
