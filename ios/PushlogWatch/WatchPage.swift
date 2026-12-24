//
//  pushlog
//  WatchPage.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import SwiftUI

/// A few words beside the clock, and a page under them.
///
/// The clock is white on every page and cannot be changed, so the strip it
/// sits in stays black even when the page turns lime.
struct WatchPage<Leading: View, Content: View>: View {
  var fill: Color?
  @ViewBuilder var leading: (WatchScale) -> Leading
  @ViewBuilder var content: (WatchScale) -> Content

  var body: some View {
    GeometryReader { proxy in
      let insets = proxy.safeAreaInsets
      let scale = WatchScale(
        size: CGSize(
          width: proxy.size.width + insets.leading + insets.trailing,
          height: proxy.size.height + insets.top + insets.bottom
        )
      )
      VStack(spacing: 0) {
        leading(scale)
          .font(WatchTheme.words(scale(15.5)))
          .foregroundStyle(WatchTheme.ink)
          .lineLimit(1)
          .minimumScaleFactor(0.7)
          .padding(.leading, scale(26))
          // The clock is on this side.
          .padding(.trailing, scale(74))
          .frame(maxWidth: .infinity, alignment: .leading)
          .frame(height: scale.clock * 2)
          .frame(height: scale.strip, alignment: .top)
        content(scale)
          .frame(maxWidth: .infinity, maxHeight: .infinity)
          .background {
            if let fill {
              UnevenRoundedRectangle(
                topLeadingRadius: scale(18),
                topTrailingRadius: scale(18),
                style: .continuous
              )
              .fill(fill)
            }
          }
      }
      .frame(width: scale.size.width, height: scale.size.height)
      .ignoresSafeArea()
    }
    .background(Color.black.ignoresSafeArea())
  }
}
