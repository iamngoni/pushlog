//
//  pushlog
//  PushlogWatchEntry.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import Foundation

/// Reps added with a button on the watch.
///
/// The watch hands these over until it hears they arrived, so the same one
/// can be delivered more than once. Its id stops it from counting twice.
struct PushlogWatchEntry: Codable, Equatable {
  let id: String
  let reps: Int

  /// Milliseconds since 1970.
  let at: Int64
  let owner: String?

  /// Marks an id as the watch's own. The phone looks for the same word.
  static let prefix = "watch-"

  /// More reps than anyone adds with one button, and enough to stop a stray
  /// number from ruining a day.
  static let mostReps = 999

  static func newID() -> String {
    prefix + UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased()
  }

  init(id: String = PushlogWatchEntry.newID(), reps: Int, at: Date, owner: String?) {
    self.id = id
    self.reps = min(max(reps, 0), Self.mostReps)
    self.at = Int64((at.timeIntervalSince1970 * 1_000).rounded())
    self.owner = owner
  }

  /// Reads one that came over from the watch. Nil when it makes no sense.
  init?(_ message: Any?) {
    guard
      let message = message as? [String: Any],
      let id = message["id"] as? String, !id.isEmpty,
      let reps = (message["reps"] as? NSNumber)?.intValue,
      (1...Self.mostReps).contains(reps),
      let at = (message["at"] as? NSNumber)?.int64Value, at > 0
    else { return nil }
    self.id = id
    self.reps = reps
    self.at = at
    owner = message["owner"] as? String
  }

  var date: Date { Date(timeIntervalSince1970: Double(at) / 1_000) }

  var message: [String: Any] {
    var message: [String: Any] = ["id": id, "reps": reps, "at": at]
    if let owner { message["owner"] = owner }
    return message
  }
}
