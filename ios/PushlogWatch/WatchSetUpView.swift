//
//  pushlog
//  WatchSetUpView.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import SwiftUI

/// Before the phone has said anything, or after someone signed out of it.
struct WatchSetUpView: View {
  var body: some View {
    WatchPage { _ in
      Text("Pushlog")
    } content: { scale in
      VStack(alignment: .leading, spacing: scale(8)) {
        WatchNumber(Text("Hello"), size: scale(62))
          .foregroundStyle(WatchTheme.ink)
        Text("Open Pushlog on your phone to see today here.")
          .font(WatchTheme.words(scale(15.5)))
          .foregroundStyle(WatchTheme.ink2)
          .fixedSize(horizontal: false, vertical: true)
      }
      .padding(.horizontal, scale(16))
      .padding(.top, scale(12))
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
  }
}
