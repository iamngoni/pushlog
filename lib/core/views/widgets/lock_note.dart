//
//  pushlog
//  lock_note.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_icons.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';

/// A promise about who can see something.
class LockNote extends StatelessWidget {
  const LockNote(this.text, {this.isCentred = false, super.key});

  final String text;
  final bool isCentred;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    return MergeSemantics(
      child: Row(
        mainAxisAlignment: isCentred
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          Icon(AppIcons.lock, size: 16, color: theme.ink2),
          const SizedBox(width: 9),
          Flexible(child: Text(text, style: AppType.note(theme.ink2))),
        ],
      ),
    );
  }
}
