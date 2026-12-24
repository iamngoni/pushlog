//
//  pushlog
//  WatchNumber.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import SwiftUI

/// A number that takes up exactly the height of its digits.
///
/// Type carries empty space above and below itself. At this size that would
/// be a fifth of the screen.
struct WatchNumber: View {
  let text: Text
  let size: CGFloat

  init(_ text: Text, size: CGFloat) {
    self.text = text
    self.size = size
  }

  /// Digits in Barlow Condensed stand 0.7 of the type size tall, and their
  /// middle is 0.05 of it below the middle of the line.
  private static let digits: CGFloat = 0.7
  private static let drop: CGFloat = 0.05

  var body: some View {
    text
      .font(WatchTheme.number(size))
      .lineLimit(1)
      .minimumScaleFactor(0.4)
      .frame(height: size * 1.2)
      .offset(y: -size * Self.drop)
      .frame(height: size * Self.digits)
  }
}
