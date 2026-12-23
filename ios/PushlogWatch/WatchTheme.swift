//
//  pushlog
//  WatchTheme.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import SwiftUI

/// The colours and type of the phone app.
///
/// Lime means reps you have done, and nothing else. A page turns lime when
/// the day is finished, or while a set is being counted.
enum WatchTheme {
  static let ink = Color(hex: 0xF3F6E8)
  static let ink2 = Color(hex: 0xB3B8A4)
  static let slot = Color(hex: 0x1F2318)
  static let slotMark = Color(hex: 0x6A7059)
  static let lime = Color(hex: 0xC8F135)
  static let onLime = Color(hex: 0x14160E)
  static let onLime2 = Color(hex: 0x465415)
  static let limeLine = Color(hex: 0xAFD51F)
  static let hand = Color(hex: 0x66830F)
  static let red = Color(hex: 0xFF806C)

  /// Numbers are read at a glance, so they are sized to the screen and not
  /// to the text setting.
  static func number(_ size: CGFloat) -> Font {
    .custom("BarlowCondensed-SemiBold", fixedSize: size)
  }

  static func words(_ size: CGFloat) -> Font {
    .custom("Barlow-SemiBold", size: size, relativeTo: .body)
  }
}

extension Color {
  init(hex: UInt32) {
    self.init(
      .sRGB,
      red: Double((hex >> 16) & 0xff) / 255,
      green: Double((hex >> 8) & 0xff) / 255,
      blue: Double(hex & 0xff) / 255
    )
  }
}
