//
//  pushlog
//  WatchSets.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import SwiftUI

/// Today's planned sets, one lane each, filling with lime as they are done.
struct WatchSets: View {
  let day: PushlogWatchDay
  let isLime: Bool
  let scale: WatchScale

  var body: some View {
    VStack(spacing: scale(2)) {
      ForEach(0..<day.sets, id: \.self) { index in
        lane(day.marks(inSet: index))
      }
    }
    .clipShape(
      RoundedRectangle(cornerRadius: isLime ? 0 : scale(12), style: .continuous)
    )
    .accessibilityElement()
    .accessibilityLabel(spoken)
  }

  private var spoken: String {
    let full = (0..<day.sets).filter {
      day.marks(inSet: $0).count == day.repsPerSet
    }
    return "\(full.count) of \(day.sets) sets full"
  }

  private func lane(_ done: [Int]) -> some View {
    GeometryReader { room in
      let side = isLime ? 0 : scale(8)
      let width = room.size.width - side * 2
      let reach = WatchRepMarks.reach(
        done: done.count,
        count: day.repsPerSet,
        width: width
      )
      ZStack(alignment: .bottomLeading) {
        if isLime {
          // The page is already the reps, so all a set needs is a floor.
          Rectangle()
            .fill(WatchTheme.onLime)
            .frame(height: 1)
        } else {
          WatchTheme.slot
          WatchTheme.lime
            .frame(width: fill(reach: reach, of: room.size.width, side: side))
        }
        WatchRepMarks(
          marks: done,
          places: day.repsPerSet,
          tick: scale(3)
        )
        .padding(.horizontal, side)
        .padding(.top, room.size.height * 0.2)
      }
    }
  }

  private func fill(reach: CGFloat, of width: CGFloat, side: CGFloat) -> CGFloat {
    if reach <= 0 { return 0 }
    return reach >= width - side * 2 ? width : reach + side
  }
}
