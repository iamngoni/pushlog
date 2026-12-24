//
//  pushlog
//  licence_page.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/page_header.dart';
import 'package:pushlog/core/views/widgets/pushlog_page.dart';

/// The licence text of one thing Pushlog is built with.
class LicencePage extends StatelessWidget {
  const LicencePage({required this.name, required this.entries, super.key});

  final String name;
  final List<LicenseEntry> entries;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final paragraphs = [
      for (final (index, entry) in entries.indexed) ...[
        if (index > 0) null,
        ...entry.paragraphs,
      ],
    ];
    return PushlogPage(
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(
          AppLayout.side,
          0,
          AppLayout.side,
          24,
        ),
        itemCount: paragraphs.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) return PageHeader(title: name);
          final paragraph = paragraphs[index - 1];
          if (paragraph == null) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 22),
              child: Container(height: 1, color: theme.line),
            );
          }
          final isCentred = paragraph.indent == LicenseParagraph.centeredIndent;
          return Padding(
            padding: EdgeInsets.only(
              top: 10,
              left: isCentred ? 0 : paragraph.indent * 14,
            ),
            child: Text(
              paragraph.text,
              textAlign: isCentred ? TextAlign.center : TextAlign.start,
              style: AppType.note(theme.ink2),
            ),
          );
        },
      ),
    );
  }
}
