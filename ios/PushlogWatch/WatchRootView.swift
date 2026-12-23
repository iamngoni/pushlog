//
//  pushlog
//  WatchRootView.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import SwiftUI

/// A set while there is one, then how hard it was, and today otherwise.
struct WatchRootView: View {
  @EnvironmentObject private var session: WatchSessionManager

  var body: some View {
    Group {
      if session.isLiveActive {
        WatchLiveView()
      } else if session.isAwaitingEffort {
        WatchEffortView()
      } else {
        WatchTodayView()
      }
    }
    .animation(.easeInOut(duration: 0.25), value: session.isLiveActive)
    .animation(.easeInOut(duration: 0.25), value: session.isAwaitingEffort)
  }
}
