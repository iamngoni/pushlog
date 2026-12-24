//
//  pushlog
//  PushlogWatchDay.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import Foundation

/// One day as the watch shows it.
struct PushlogWatchDay: Equatable {
  let reps: Int

  /// One number for each rep, in the order they were done.
  let marks: [Int]
  let sets: Int
  let repsPerSet: Int
  let next: PushlogWatchPlannedDay?

  var target: Int { sets * repsPerSet }
  var left: Int { max(target - reps, 0) }
  var isPlanned: Bool { target > 0 }
  var isDone: Bool { isPlanned && reps >= target }

  /// The reps that have gone into the set at `index`. It does not matter how
  /// they were done: 20 in one go finish a set of 14 and start the next.
  func marks(inSet index: Int) -> [Int] {
    Array(marks.dropFirst(index * repsPerSet).prefix(repsPerSet))
  }
}
