//
//  pushlog
//  WatchButton.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import SwiftUI

/// The buttons along the bottom. Their outer corners follow the curve of the
/// screen, which leaves them as large as the watch allows.
struct WatchButtonStyle: ButtonStyle {
  enum Side { case left, right, both }

  let scale: WatchScale
  var side = Side.both
  var fill = WatchTheme.slot

  func makeBody(configuration: Configuration) -> some View {
    let near = scale(16)
    let far = scale(30)
    configuration.label
      .frame(maxWidth: .infinity)
      .frame(height: scale(46))
      .background(
        UnevenRoundedRectangle(
          topLeadingRadius: near,
          bottomLeadingRadius: side == .right ? near : far,
          bottomTrailingRadius: side == .left ? near : far,
          topTrailingRadius: near,
          style: .continuous
        )
        .fill(fill)
      )
      .contentShape(Rectangle())
      .scaleEffect(configuration.isPressed ? 0.96 : 1)
      .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
  }
}
