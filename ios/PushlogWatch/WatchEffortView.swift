//
//  pushlog
//  WatchEffortView.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import SwiftUI
import WatchKit

/// How hard the set was, before it is kept.
struct WatchEffortView: View {
  @EnvironmentObject private var session: WatchSessionManager

  /// Where the crown is. 0 until it has been turned.
  @State private var crown = 0.0
  @FocusState private var isListening: Bool

  var body: some View {
    WatchPage { _ in
      Text("How hard?")
    } content: { scale in
      VStack(spacing: 0) {
        answer(scale)
          .frame(height: scale(56))
          .padding(.top, scale(8))
        Spacer(minLength: scale(4))
        bars(scale)
          .frame(height: scale(60))
          .padding(.horizontal, scale(12))
        Spacer(minLength: scale(4))
        done(scale)
          .padding(.horizontal, scale(14))
          .padding(.bottom, scale(13))
      }
    }
    .focusable()
    .focused($isListening)
    .digitalCrownRotation(
      $crown,
      from: 0,
      through: 10,
      by: 1,
      sensitivity: .low,
      isContinuous: false,
      isHapticFeedbackEnabled: true
    )
    .onAppear {
      isListening = true
      crown = Double(session.effortScore ?? 0)
    }
    .onChange(of: crown) { _, turned in
      let score = Int(turned.rounded())
      if score > 0 { session.setEffort(score) }
    }
  }

  @ViewBuilder
  private func answer(_ scale: WatchScale) -> some View {
    if let score = session.effortScore {
      HStack(alignment: .bottom, spacing: scale(8)) {
        WatchNumber(Text("\(score)"), size: scale(78))
          .foregroundStyle(WatchTheme.ink)
          .contentTransition(.numericText())
        Text(WatchWords.effort(score))
          .font(WatchTheme.words(scale(19)))
          .foregroundStyle(WatchTheme.ink2)
      }
      .fixedSize()
      .accessibilityElement(children: .combine)
    } else {
      Text("Tap a bar, or turn the crown")
        .font(WatchTheme.words(scale(15.5)))
        .foregroundStyle(WatchTheme.ink2)
        .multilineTextAlignment(.center)
        .minimumScaleFactor(0.7)
        .padding(.horizontal, scale(24))
    }
  }

  private func bars(_ scale: WatchScale) -> some View {
    GeometryReader { room in
      WatchEffortBars(score: session.effortScore ?? 0)
        .contentShape(Rectangle())
        .gesture(
          DragGesture(minimumDistance: 0).onChanged { touch in
            choose(at: touch.location.x / max(room.size.width, 1))
          }
        )
    }
    .accessibilityElement()
    .accessibilityLabel("How hard was it?")
    .accessibilityValue(
      session.effortScore.map { "\($0), \(WatchWords.effort($0))" } ?? "Not rated"
    )
    .accessibilityAdjustableAction { direction in
      let score = session.effortScore ?? 0
      set(direction == .increment ? score + 1 : score - 1)
    }
  }

  private func done(_ scale: WatchScale) -> some View {
    Button {
      session.saveFromWatch()
    } label: {
      Text(session.isSaving ? "Saving" : "Done")
        .font(WatchTheme.words(scale(17.5)))
        .foregroundStyle(WatchTheme.onLime)
    }
    .buttonStyle(
      WatchButtonStyle(
        scale: scale,
        fill: session.isSaving ? WatchTheme.ink2 : WatchTheme.ink
      )
    )
    .disabled(session.isSaving)
    .accessibilityHint("Saves the set on your phone")
  }

  private func choose(at share: CGFloat) {
    set(Int((share * 10).rounded(.down)) + 1)
  }

  private func set(_ score: Int) {
    let score = min(max(score, 1), 10)
    guard score != session.effortScore else { return }
    WKInterfaceDevice.current().play(.click)
    session.setEffort(score)
    crown = Double(score)
  }
}
