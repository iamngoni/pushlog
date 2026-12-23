//
//  pushlog
//  WatchRepMarks.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import SwiftUI

/// A row of reps, one mark each, drawn the way the phone draws them.
///
/// A measured rep is as tall as it was deep, with a slanted top. One that
/// was added by hand is flat, because its depth is not known. One still to
/// go is a tick on the floor.
struct WatchRepMarks: View {
  /// See `PushlogWatchToday.marks`.
  let marks: [Int]

  /// Places in the row, counting the ones still to go.
  let places: Int
  var color = WatchTheme.onLime
  var byHand = WatchTheme.hand
  var toGo = WatchTheme.slotMark
  var tick: CGFloat = 3

  private static let shallowest = 45
  private static let deepest = 100

  var body: some View {
    Canvas { context, size in
      let count = max(places, marks.count)
      guard count > 0 else { return }
      let row = Self.row(count: count, width: size.width)
      for index in 0..<count {
        let level = index < marks.count ? marks[index] : nil
        let height = height(of: level, in: size.height)
        let slant = (level ?? 0) >= Self.shallowest
          ? min(row.mark * 0.62, height * 0.6)
          : 0
        let left = CGFloat(index) * row.pitch
        var path = Path()
        path.move(to: CGPoint(x: left, y: size.height))
        path.addLine(to: CGPoint(x: left, y: size.height - height + slant))
        path.addLine(to: CGPoint(x: left + row.mark, y: size.height - height))
        path.addLine(to: CGPoint(x: left + row.mark, y: size.height))
        path.closeSubpath()
        context.fill(path, with: .color(self.color(of: level)))
      }
    }
    // Whatever these belong to already says how many there are.
    .accessibilityHidden(true)
  }

  private func color(of level: Int?) -> Color {
    guard let level else { return toGo }
    return level == 0 ? byHand : color
  }

  private func height(of level: Int?, in room: CGFloat) -> CGFloat {
    guard let level else { return tick }
    guard level >= Self.shallowest else { return room * 0.5 }
    let share = CGFloat(min(level, Self.deepest) - Self.shallowest)
      / CGFloat(Self.deepest - Self.shallowest)
    return room * (0.22 + 0.78 * share)
  }

  /// Marks take half of the space they are given, up to a width where they
  /// would stop looking like marks.
  static func row(count: Int, width: CGFloat) -> (pitch: CGFloat, mark: CGFloat) {
    let widest: CGFloat = 11
    guard count > 1 else { return (0, min(widest, width)) }
    let pitch = width / (CGFloat(count) - 0.5)
    let mark = min(pitch * 0.5, widest)
    return ((width - mark) / CGFloat(count - 1), mark)
  }

  /// How far the row reaches once `done` of its marks are in, which is where
  /// the lime behind them ends.
  static func reach(done: Int, count: Int, width: CGFloat) -> CGFloat {
    guard done > 0 else { return 0 }
    guard done < count else { return width }
    let row = row(count: count, width: width)
    return CGFloat(done) * row.pitch - (row.pitch - row.mark) / 2
  }
}
