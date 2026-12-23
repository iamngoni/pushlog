//
//  pushlog
//  WatchTodayView.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import SwiftUI

/// Today: how many are done, how many are left, and two buttons that add
/// some.
struct WatchTodayView: View {
  @EnvironmentObject private var session: WatchSessionManager

  var body: some View {
    // Turns to the new day by itself, on a watch left open at midnight.
    TimelineView(.everyMinute) { context in
      if let day = session.day(at: context.date) {
        WatchDayView(day: day)
      } else {
        WatchSetUpView()
      }
    }
  }
}
