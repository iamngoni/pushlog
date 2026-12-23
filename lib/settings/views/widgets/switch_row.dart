//
//  pushlog
//  switch_row.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/views/widgets/ledger_row.dart';
import 'package:pushlog/core/views/widgets/settling_switch.dart';

/// Something that is either on or off, and what that means.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    required this.label,
    required this.detail,
    required this.isOn,
    required this.onChanged,
    this.value,
    this.hasRule = true,
    super.key,
  });

  final String label;
  final String detail;
  final bool isOn;
  final Future<void> Function({required bool isOn})? onChanged;
  final String? value;
  final bool hasRule;

  @override
  Widget build(BuildContext context) {
    return LedgerRow(
      label: label,
      detail: detail,
      value: value,
      minHeight: 59,
      hasRule: hasRule,
      // With nothing to switch, the line above says why.
      trailing: onChanged == null
          ? const SizedBox.shrink()
          : SettlingSwitch(isOn: isOn, onChanged: onChanged, label: label),
    );
  }
}
