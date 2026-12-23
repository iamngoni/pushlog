//
//  pushlog
//  WatchScale.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import CoreGraphics

/// How one watch compares with the 208 by 248 point one these pages were
/// drawn on.
struct WatchScale {
  let size: CGSize

  /// Points from the top of the screen to the middle of the clock.
  let clock: CGFloat

  /// Height of the strip the clock sits in.
  let strip: CGFloat

  /// Size of one drawn point.
  let unit: CGFloat

  /// What the pages need under the strip.
  private static let drawnHeight: CGFloat = 206

  /// Where watchOS puts the clock, by height of screen. It says nowhere, and
  /// it is not in proportion: these were measured.
  private static let clocks: [Int: CGFloat] = [
    197: 15.25,  // 40 mm
    215: 20.5,  // 41 mm
    223: 22.25,  // 42 mm
    224: 17.25,  // 44 mm
    242: 23,  // 45 mm
    248: 25.5,  // 46 mm
    251: 27.5,  // 49 mm
    257: 28,  // 49 mm, Ultra 3 and later
  ]

  init(size: CGSize) {
    let wide = size.width / 208
    self.size = size
    clock = Self.clocks[Int(size.height.rounded())] ?? size.height * 0.098
    strip = clock + 16 * wide
    unit = min(wide, (size.height - strip) / Self.drawnHeight)
  }

  func callAsFunction(_ points: CGFloat) -> CGFloat { points * unit }
}
