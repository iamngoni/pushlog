//
//  pushlog
//  WatchNextSession.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import SwiftUI

/// What is coming, on a day the plan asks for nothing.
struct WatchNextSession: View {
  let next: PushlogWatchPlannedDay?
  let scale: WatchScale

  var body: some View {
    VStack(alignment: .leading, spacing: scale(2)) {
      if let next {
        Text(WatchWords.dayName(next.day))
          .foregroundStyle(WatchTheme.ink)
        Text(WatchWords.sets(next))
          .foregroundStyle(WatchTheme.ink2)
      } else {
        Text("Make the next one on your phone.")
          .foregroundStyle(WatchTheme.ink2)
      }
    }
    .font(WatchTheme.words(scale(15.5)))
    .minimumScaleFactor(0.7)
    .padding(.horizontal, scale(14))
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .background(
      RoundedRectangle(cornerRadius: scale(12), style: .continuous)
        .fill(WatchTheme.slot)
    )
    .accessibilityElement(children: .combine)
  }
}
