//
//  pushlog
//  WatchEffortBars.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import SwiftUI

/// Ten bars under one slope, filled up to the one chosen.
struct WatchEffortBars: View {
  let score: Int

  var body: some View {
    Canvas { context, size in
      let pitch = size.width / 9.78
      let width = pitch * 0.777
      let shortest = size.height * 0.233
      let rise = (size.height - shortest) / 10
      for bar in 0..<10 {
        let left = CGFloat(bar) * pitch
        let low = size.height - shortest - rise * CGFloat(bar)
        var path = Path()
        path.move(to: CGPoint(x: left, y: size.height))
        path.addLine(to: CGPoint(x: left, y: low))
        path.addLine(to: CGPoint(x: left + width, y: low - rise))
        path.addLine(to: CGPoint(x: left + width, y: size.height))
        path.closeSubpath()
        context.fill(
          path,
          with: .color(bar < score ? WatchTheme.ink : WatchTheme.slot)
        )
      }
    }
  }
}
