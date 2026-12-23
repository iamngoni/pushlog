//
//  pushlog
//  WatchWords.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import Foundation

/// How things are said on the watch. The phone uses the same words.
enum WatchWords {
  static func reps(_ count: Int) -> String {
    count == 1 ? "1 rep" : "\(count) reps"
  }

  static func effort(_ score: Int) -> String {
    switch score {
    case ...3: "light"
    case ...6: "moderate"
    case ...8: "hard"
    default: "all out"
    }
  }

  /// `Friday`
  static func dayName(_ key: String) -> String {
    guard let date = PushlogWatchLog.date(of: key) else { return key }
    return date.formatted(.dateTime.weekday(.wide))
  }

  static func sets(_ planned: PushlogWatchPlannedDay) -> String {
    planned.sets == 1
      ? "1 set of \(planned.repsPerSet)"
      : "\(planned.sets) sets of \(planned.repsPerSet)"
  }
}
