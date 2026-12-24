//
//  pushlog
//  PushlogWatchStore.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import Foundation

/// What the watch should show, and reps from it that are waiting to go into
/// the training log.
///
/// Both are kept on disk. The watch can ask for one or hand over the other
/// while Pushlog is closed. iOS then wakes this half of the app, and the
/// half that owns the log is not running.
final class PushlogWatchStore {
  private enum Key {
    static let today = "pushlog.watch.today"
    static let entries = "pushlog.watch.entries"
  }

  private let defaults: UserDefaults

  init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
  }

  /// Exactly as the app sent it. Nil when nobody is signed in.
  var today: [String: Any]? { defaults.dictionary(forKey: Key.today) }

  /// False when it holds something neither a file nor the watch can take.
  func keep(today: [String: Any]) -> Bool {
    guard PropertyListSerialization.propertyList(today, isValidFor: .binary) else {
      return false
    }
    defaults.set(today, forKey: Key.today)
    return true
  }

  var entries: [PushlogWatchEntry] {
    guard let data = defaults.data(forKey: Key.entries) else { return [] }
    return (try? JSONDecoder().decode([PushlogWatchEntry].self, from: data)) ?? []
  }

  /// Keeps the ones not already here.
  func add(_ arrived: [PushlogWatchEntry]) {
    let waiting = entries
    var known = Set(waiting.map(\.id))
    let fresh = arrived.filter { known.insert($0.id).inserted }
    guard !fresh.isEmpty else { return }
    save(waiting + fresh)
  }

  func remove(ids: [String]) {
    let gone = Set(ids)
    save(entries.filter { !gone.contains($0.id) })
  }

  func forget() {
    defaults.removeObject(forKey: Key.today)
    defaults.removeObject(forKey: Key.entries)
  }

  private func save(_ entries: [PushlogWatchEntry]) {
    guard !entries.isEmpty, let data = try? JSONEncoder().encode(entries) else {
      defaults.removeObject(forKey: Key.entries)
      return
    }
    defaults.set(data, forKey: Key.entries)
  }
}
