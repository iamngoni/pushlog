//
//  pushlog
//  settling_switch.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/views/widgets/pushlog_switch.dart';

/// A switch whose change can take a moment or be turned down, such as one
/// that has to ask the phone for permission first.
///
/// It moves as soon as it is tapped, waits for the answer, and goes back if
/// the answer was no.
class SettlingSwitch extends StatefulWidget {
  const SettlingSwitch({
    required this.isOn,
    required this.onChanged,
    this.label,
    super.key,
  });

  final bool isOn;

  /// Null when it cannot be switched at all.
  final Future<void> Function({required bool isOn})? onChanged;

  /// See [PushlogSwitch.label].
  final String? label;

  @override
  State<SettlingSwitch> createState() => _SettlingSwitchState();
}

class _SettlingSwitchState extends State<SettlingSwitch> {
  /// Where it was asked to go, until that is settled.
  final ValueNotifier<bool?> wanted = ValueNotifier(null);

  Future<void> change({required bool isOn}) async {
    wanted.value = isOn;
    try {
      await widget.onChanged?.call(isOn: isOn);
    } finally {
      if (mounted) wanted.value = null;
    }
  }

  @override
  void dispose() {
    wanted.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool?>(
      valueListenable: wanted,
      builder: (context, going, _) => PushlogSwitch(
        isOn: going ?? widget.isOn,
        onChanged: going != null || widget.onChanged == null
            ? null
            : (isOn) => unawaited(change(isOn: isOn)),
        label: widget.label,
      ),
    );
  }
}
