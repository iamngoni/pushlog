//
//  pushlog
//  PushlogPhoneChannel.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import CoreMotion
import Flutter
import UIKit

/// What the counting screen needs from the phone itself.
///
/// Counting starts without a tap, because the person's hands are on the
/// floor. That is only safe once the phone is lying on its back: held in a
/// hand, a still face looks exactly like someone ready at the top of a rep.
final class PushlogPhoneChannel: NSObject, FlutterStreamHandler {
  private let motion = CMMotionManager()
  private var sink: FlutterEventSink?
  private var isFlat: Bool?

  func register(with messenger: FlutterBinaryMessenger) {
    let methods = FlutterMethodChannel(name: "pushlog/phone", binaryMessenger: messenger)
    methods.setMethodCallHandler { call, result in
      switch call.method {
      case "keepAwake":
        UIApplication.shared.isIdleTimerDisabled = (call.arguments as? Bool) ?? false
        result(nil)
      case "openSettings":
        guard let url = URL(string: UIApplication.openSettingsURLString) else {
          result(false)
          return
        }
        UIApplication.shared.open(url) { result($0) }
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    let flatness = FlutterEventChannel(name: "pushlog/phone/flat", binaryMessenger: messenger)
    flatness.setStreamHandler(self)
  }

  func onListen(
    withArguments arguments: Any?,
    eventSink events: @escaping FlutterEventSink
  ) -> FlutterError? {
    // The simulator has no accelerometer. Saying nothing leaves the screen
    // to go by the face alone.
    guard motion.isAccelerometerAvailable else { return nil }
    sink = events
    isFlat = nil
    motion.accelerometerUpdateInterval = 0.1
    motion.startAccelerometerUpdates(to: .main) { [weak self] data, _ in
      guard let self, let data else { return }
      self.report(pull: -data.acceleration.z)
    }
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    motion.stopAccelerometerUpdates()
    sink = nil
    return nil
  }

  /// `pull` is 1 with the phone on its back and 0 with it upright. The gap
  /// between the two limits stops a soft carpet from switching it on and off.
  private func report(pull: Double) {
    let next: Bool
    if pull > 0.93 {
      next = true
    } else if pull < 0.86 {
      next = false
    } else {
      return
    }
    guard next != isFlat else { return }
    isFlat = next
    sink?(next)
  }
}
