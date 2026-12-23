//
//  pushlog
//  phone_service.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/services.dart';

/// The phone as an object on the floor: which way up it is, and whether its
/// screen stays on.
class PhoneService {
  const PhoneService({
    MethodChannel methods = const MethodChannel(channelName),
    EventChannel flatness = const EventChannel(flatChannelName),
  }) : _methods = methods,
       _flatness = flatness;

  static const channelName = 'pushlog/phone';
  static const flatChannelName = 'pushlog/phone/flat';

  final MethodChannel _methods;
  final EventChannel _flatness;

  /// True while the phone lies on its back. Says nothing at all on a device
  /// that cannot tell.
  Stream<bool> get flatness => _flatness
      .receiveBroadcastStream()
      .where((event) => event is bool)
      .cast<bool>()
      .handleError((_) {}, test: (error) => error is PlatformException)
      .handleError((_) {}, test: (error) => error is MissingPluginException);

  /// Nobody touches the phone during a set, so left alone it would lock
  /// itself partway through a long one.
  Future<void> keepAwake({required bool isOn}) async {
    try {
      await _methods.invokeMethod<void>('keepAwake', isOn);
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  /// Opens Pushlog's own page in the phone's settings.
  Future<bool> openSettings() async {
    try {
      return await _methods.invokeMethod<bool>('openSettings') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
