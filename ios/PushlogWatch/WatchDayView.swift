//
//  pushlog
//  WatchDayView.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import SwiftUI

/// One day, once the phone has said what is on it.
struct WatchDayView: View {
  @EnvironmentObject private var session: WatchSessionManager
  @Environment(\.isLuminanceReduced) private var isDimmed

  let day: PushlogWatchDay

  /// A lit page would stay on the wrist all evening, so with the wrist down
  /// it goes dark again.
  private var isLime: Bool { day.isDone && !isDimmed }
  private var ink: Color { isLime ? WatchTheme.onLime : WatchTheme.ink }

  private var headline: String {
    if day.isDone { return "Done for today" }
    if day.isPlanned { return "\(day.left) to go" }
    return day.next == nil ? "Plan finished" : "Rest day"
  }

  var body: some View {
    WatchPage(fill: isLime ? WatchTheme.lime : nil) { scale in
      if session.adding > 0 {
        undo(scale)
      } else {
        Text(headline)
      }
    } content: { scale in
      VStack(spacing: 0) {
        WatchNumber(count, size: scale(86))
          .foregroundStyle(ink)
          .contentTransition(.numericText())
          .padding(.horizontal, scale(12))
          .padding(.top, scale(isLime ? 11 : 6))
          .accessibilityLabel(spokenCount)
        Spacer(minLength: scale(6))
        middle(scale)
          .frame(height: scale(64))
          .padding(.horizontal, scale(12))
        Spacer(minLength: scale(6))
        HStack(spacing: scale(8)) {
          addButton(1, side: .left, scale: scale)
          addButton(10, side: .right, scale: scale)
        }
        .padding(.horizontal, scale(14))
        .padding(.bottom, scale(13))
      }
    }
    .animation(.snappy(duration: 0.25), value: day)
  }

  private var count: Text {
    guard day.isPlanned else {
      return day.reps == 0 && day.next != nil ? Text("Rest") : Text("\(day.reps)")
    }
    guard !day.isDone else { return Text("\(day.reps)") }
    return Text("\(day.reps)")
      + Text("/\(day.target)").foregroundColor(WatchTheme.slotMark)
  }

  private var spokenCount: String {
    day.isPlanned && !day.isDone
      ? "\(WatchWords.reps(day.reps)) of \(day.target)"
      : "\(WatchWords.reps(day.reps)) today"
  }

  @ViewBuilder
  private func middle(_ scale: WatchScale) -> some View {
    if day.isPlanned {
      WatchSets(day: day, isLime: isLime, scale: scale)
    } else {
      WatchNextSession(next: day.next, scale: scale)
    }
  }

  private func undo(_ scale: WatchScale) -> some View {
    Button {
      session.undoAdding()
    } label: {
      Text("Undo \(session.adding)")
        .padding(.horizontal, scale(12))
        .frame(height: scale(29))
        .background(Capsule().fill(WatchTheme.slot))
        // The whole strip can be pressed.
        .frame(maxHeight: .infinity)
        .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .offset(x: -scale(8))
    .accessibilityLabel("Take back \(WatchWords.reps(session.adding))")
  }

  private func addButton(
    _ reps: Int,
    side: WatchButtonStyle.Side,
    scale: WatchScale
  ) -> some View {
    Button {
      session.add(reps)
    } label: {
      Text("+\(reps)")
        .font(WatchTheme.number(scale(25)))
        .foregroundStyle(ink)
    }
    .buttonStyle(
      WatchButtonStyle(
        scale: scale,
        side: side,
        fill: isLime ? WatchTheme.limeLine : WatchTheme.slot
      )
    )
    .accessibilityLabel("Add \(WatchWords.reps(reps))")
  }
}
