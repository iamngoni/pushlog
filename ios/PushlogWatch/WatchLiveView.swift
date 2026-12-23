//
//  pushlog
//  WatchLiveView.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import SwiftUI
import WatchKit

/// The set being counted on the phone.
///
/// The whole screen is one button, because it is pressed with a nose or a
/// knuckle: a tap pauses, and holding it ends the set.
struct WatchLiveView: View {
  @EnvironmentObject private var session: WatchSessionManager
  @EnvironmentObject private var workout: WatchWorkoutManager
  @Environment(\.isLuminanceReduced) private var isDimmed

  @State private var pressedAt: Date?
  @State private var hold: CGFloat = 0
  @State private var completion = PushlogWatchHoldCompletion()
  @State private var timer: Task<Void, Never>?

  private let policy = PushlogWatchHoldPolicy()

  /// Drawn when the set has no number to aim for.
  private static let openPlaces = 10

  private var isPaused: Bool { session.isPaused || workout.isPaused }
  private var isLit: Bool { !isPaused && !isDimmed }

  private var pulse: Int {
    Int(max(session.currentHeartRate, workout.heartRate).rounded())
  }

  private var places: Int {
    max(session.liveTarget > 0 ? session.liveTarget : Self.openPlaces, session.liveReps)
  }

  /// One for every rep, even if the phone is older than this and only sends
  /// how many there are.
  private var marks: [Int] {
    let known = session.liveMarks.prefix(session.liveReps)
    return known + Array(repeating: 1, count: session.liveReps - known.count)
  }

  var body: some View {
    WatchPage(fill: isLit ? WatchTheme.lime : nil) { scale in
      reading(scale)
    } content: { scale in
      VStack(spacing: 0) {
        WatchNumber(Text("\(session.liveReps)"), size: scale(168))
          .foregroundStyle(numberColor)
          .contentTransition(.numericText())
          .padding(.horizontal, scale(12))
          .padding(.top, scale(14))
        Spacer(minLength: scale(4))
        WatchRepMarks(
          marks: marks,
          places: places,
          color: isLit ? WatchTheme.onLime : WatchTheme.lime,
          toGo: isLit ? WatchTheme.hand : WatchTheme.slotMark,
          tick: scale(3.5)
        )
        .frame(height: scale(26))
        .padding(.horizontal, scale(24))
        Spacer(minLength: scale(4))
        words(scale)
          .padding(.bottom, scale(16))
      }
      .animation(.snappy(duration: 0.2), value: session.liveReps)
    }
    .contentShape(Rectangle())
    .gesture(press)
    .onDisappear(perform: letGo)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(WatchWords.reps(session.liveReps))
    .accessibilityValue(isPaused ? "Paused" : "Counting")
    .accessibilityAddTraits(.updatesFrequently)
    .accessibilityAction(named: isPaused ? "Go on" : "Pause") {
      session.togglePauseFromWatch()
    }
    .accessibilityAction(named: "End set") {
      session.requestEndFromWatch()
    }
  }

  private var numberColor: Color {
    if isPaused { return WatchTheme.slotMark }
    return isDimmed ? WatchTheme.lime : WatchTheme.onLime
  }

  @ViewBuilder
  private func reading(_ scale: WatchScale) -> some View {
    if isPaused {
      Text("Paused")
    } else if pulse > 0 {
      HStack(spacing: scale(5)) {
        Image(systemName: "heart.fill")
          .font(.system(size: scale(13)))
          .foregroundStyle(WatchTheme.red)
        Text("\(pulse)")
      }
    } else {
      Text("Counting")
    }
  }

  /// Says what the screen does, and shows a hold getting there.
  private func words(_ scale: WatchScale) -> some View {
    let isHolding = hold > 0.12
    let ink = isLit ? WatchTheme.onLime : WatchTheme.ink
    return Text(
      isHolding
        ? "Keep holding to end"
        : isPaused ? "Tap to go on, hold to end" : "Tap pauses, hold ends"
    )
    .font(WatchTheme.words(scale(14.5)))
    .lineLimit(1)
    .minimumScaleFactor(0.7)
    .foregroundStyle(ink)
    .padding(.horizontal, scale(12))
    .frame(height: scale(24))
    .background(alignment: .leading) {
      if isHolding {
        GeometryReader { room in
          Capsule().fill(ink.opacity(0.14))
          Capsule()
            .fill(ink.opacity(0.24))
            .frame(width: room.size.width * hold)
        }
        .clipShape(Capsule())
      }
    }
    .padding(.horizontal, scale(12))
  }

  private var press: some Gesture {
    DragGesture(minimumDistance: 0)
      .onChanged { _ in startHolding() }
      .onEnded { _ in release() }
  }

  private func startHolding() {
    guard timer == nil else { return }
    pressedAt = Date()
    completion.reset()
    withAnimation(.linear(duration: PushlogWatchHoldPolicy.holdDuration)) {
      hold = 1
    }
    timer = Task { @MainActor in
      try? await Task.sleep(for: .seconds(PushlogWatchHoldPolicy.holdDuration))
      guard !Task.isCancelled else { return }
      end()
    }
  }

  private func release() {
    let held = pressedAt.map { Date().timeIntervalSince($0) } ?? 0
    if !completion.didComplete {
      switch policy.action(for: held) {
      case .togglePause: session.togglePauseFromWatch()
      case .end: end()
      case .none: break
      }
    }
    letGo()
  }

  private func end() {
    guard completion.completeIfNeeded() else { return }
    WKInterfaceDevice.current().play(.stop)
    session.requestEndFromWatch()
  }

  private func letGo() {
    timer?.cancel()
    timer = nil
    pressedAt = nil
    withAnimation(.easeOut(duration: 0.18)) { hold = 0 }
  }
}
