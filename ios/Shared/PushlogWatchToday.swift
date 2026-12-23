//
//  pushlog
//  PushlogWatchToday.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import Foundation

/// A session coming up, so the watch can turn to the right day at midnight
/// without the phone.
struct PushlogWatchPlannedDay: Codable, Equatable {
  /// `2026-08-28`
  let day: String
  let sets: Int
  let repsPerSet: Int
}

/// What the phone last said about today.
struct PushlogWatchToday: Codable, Equatable {
  /// Whose day it is. Reps logged for one person never reach another.
  let owner: String
  let day: String
  let reps: Int

  /// One number for each rep: its depth, 1 when the camera saw it but did
  /// not save how deep, and 0 when it was added by hand.
  let marks: [Int]
  let sets: Int
  let repsPerSet: Int
  let ahead: [PushlogWatchPlannedDay]

  /// Reps from the watch that have arrived.
  let kept: [String]

  /// Reads what came over from the phone. Nil when it is not all there.
  init?(_ message: Any?) {
    guard
      let message = message as? [String: Any],
      JSONSerialization.isValidJSONObject(message),
      let data = try? JSONSerialization.data(withJSONObject: message),
      let today = try? JSONDecoder().decode(PushlogWatchToday.self, from: data)
    else { return nil }
    self = today
  }

  init(
    owner: String,
    day: String,
    reps: Int,
    marks: [Int] = [],
    sets: Int = 0,
    repsPerSet: Int = 0,
    ahead: [PushlogWatchPlannedDay] = [],
    kept: [String] = []
  ) {
    self.owner = owner
    self.day = day
    self.reps = reps
    self.marks = marks
    self.sets = sets
    self.repsPerSet = repsPerSet
    self.ahead = ahead
    self.kept = kept
  }
}
