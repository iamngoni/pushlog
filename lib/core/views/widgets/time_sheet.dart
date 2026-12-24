//
//  pushlog
//  time_sheet.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/cupertino.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/core/views/widgets/pushlog_sheet.dart';
import 'package:pushlog/l10n/l10n.dart';

/// Picks a time of day.
class TimeSheet extends StatefulWidget {
  const TimeSheet({required this.hour, required this.minute, super.key});

  final int hour;
  final int minute;

  /// The new time, or null when the sheet was put away.
  static Future<({int hour, int minute})?> ask(
    BuildContext context, {
    required int hour,
    required int minute,
  }) => PushlogSheet.show<({int hour, int minute})>(
    context,
    builder: (_) => TimeSheet(hour: hour, minute: minute),
  );

  @override
  State<TimeSheet> createState() => _TimeSheetState();
}

class _TimeSheetState extends State<TimeSheet> {
  late final ValueNotifier<DateTime> time = ValueNotifier(
    DateTime(2026, 1, 1, widget.hour, widget.minute),
  );

  void save() => Navigator.of(
    context,
  ).pop((hour: time.value.hour, minute: time.value.minute));

  @override
  void dispose() {
    time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppLayout.side,
        6,
        AppLayout.side,
        12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.timeTitle,
              style: AppType.number(38, color: theme.ink),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 208,
            child: CupertinoTheme(
              data: CupertinoThemeData(
                brightness: theme.brightness,
                textTheme: CupertinoTextThemeData(
                  dateTimePickerTextStyle: AppType.number(
                    30,
                    color: theme.ink,
                  ),
                ),
              ),
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.time,
                initialDateTime: time.value,
                use24hFormat: MediaQuery.alwaysUse24HourFormatOf(context),
                itemExtent: 42,
                onDateTimeChanged: (next) => time.value = next,
              ),
            ),
          ),
          const SizedBox(height: 14),
          ValueListenableBuilder<DateTime>(
            valueListenable: time,
            builder: (context, chosen, _) => PushlogButton(
              label: l10n.timeSave(formatClock(context, chosen)),
              onPressed: save,
            ),
          ),
        ],
      ),
    );
  }
}
