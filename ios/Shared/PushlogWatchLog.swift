//
//  pushlog
//  PushlogWatchLog.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import Foundation

/// The watch's copy of today: what the phone last said, and any reps added
/// here that the phone has not confirmed.
///
/// The two are kept apart so that nothing is lost or counted twice. An entry
/// stays until the phone names it as one it has, however long the phone is
/// away and however often the entry has to be sent.
struct PushlogWatchLog: Codable, Equatable {
  private(set) var today: PushlogWatchToday?
  private(set) var entries: [PushlogWatchEntry] = []

  /// Long after this an entry has no way back to the phone.
  static let longestWait: TimeInterval = 60 * 60 * 24 * 60

  /// Takes the phone's word for today, and lets go of the entries it has.
  mutating func hear(_ today: PushlogWatchToday, at now: Date = Date()) {
    self.today = today
    let kept = Set(today.kept)
    entries.removeAll { entry in
      kept.contains(entry.id)
        || (entry.owner != nil && entry.owner != today.owner)
        || now.timeIntervalSince(entry.date) > Self.longestWait
    }
  }

  /// Someone signed out of the phone.
  mutating func forget() {
    today = nil
    entries = []
  }

  /// Nil when there is nobody to add them for.
  @discardableResult
  mutating func add(
    _ reps: Int,
    at now: Date = Date(),
    id: String = PushlogWatchEntry.newID()
  ) -> PushlogWatchEntry? {
    guard let today, reps > 0 else { return nil }
    let entry = PushlogWatchEntry(id: id, reps: reps, at: now, owner: today.owner)
    entries.append(entry)
    return entry
  }

  /// Today as it stands at `now`, with `adding` reps that can still be taken
  /// back. Nil until the phone has said anything.
  func day(
    at now: Date = Date(),
    adding: Int = 0,
    timeZone: TimeZone = .current
  ) -> PushlogWatchDay? {
    guard let today else { return nil }
    let key = max(Self.key(for: now, timeZone: timeZone), today.day)
    let isSameDay = key == today.day
    let planned = isSameDay
      ? PushlogWatchPlannedDay(
        day: key,
        sets: today.sets,
        repsPerSet: today.repsPerSet
      )
      : today.ahead.first { $0.day == key }

    let base = isSameDay ? today.reps : 0
    var marks = isSameDay ? Array(today.marks.prefix(base)) : []
    // The phone stops listing them after a few hundred.
    marks += Array(repeating: 1, count: base - marks.count)

    let added = entries
      .filter { Self.key(for: $0.date, timeZone: timeZone) == key }
      .reduce(0) { $0 + $1.reps } + max(adding, 0)
    marks += Array(repeating: 0, count: added)

    return PushlogWatchDay(
      reps: base + added,
      marks: marks,
      sets: planned?.sets ?? 0,
      repsPerSet: planned?.repsPerSet ?? 0,
      next: today.ahead.first { $0.day > key }
    )
  }

  /// `2026-08-28`, the same on every watch whatever calendar it is set to.
  static func key(for date: Date, timeZone: TimeZone = .current) -> String {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = timeZone
    let parts = calendar.dateComponents([.year, .month, .day], from: date)
    return String(
      format: "%04d-%02d-%02d",
      parts.year ?? 0,
      parts.month ?? 0,
      parts.day ?? 0
    )
  }

  /// Midnight at the start of a day written as `2026-08-28`.
  static func date(of key: String, timeZone: TimeZone = .current) -> Date? {
    let parts = key.split(separator: "-").compactMap { Int($0) }
    guard parts.count == 3 else { return nil }
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = timeZone
    return calendar.date(
      from: DateComponents(year: parts[0], month: parts[1], day: parts[2])
    )
  }
}
