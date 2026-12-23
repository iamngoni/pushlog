//
//  pushlog
//  PushlogWatchLogTests.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import XCTest
@testable import Runner

/// The same checks as `WatchLogTest.kt`. The two watches follow one set of
/// rules, written twice.
class PushlogWatchLogTests: XCTestCase {
  private let harare = TimeZone(identifier: "Africa/Harare")!

  private func at(_ day: Int, hour: Int = 9) -> Date {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = harare
    return calendar.date(
      from: DateComponents(year: 2026, month: 12, day: day, hour: hour)
    )!
  }

  private func today(
    day: String = "2026-12-23",
    reps: Int = 0,
    marks: [Int]? = nil,
    sets: Int = 3,
    kept: [String] = [],
    owner: String = "alex"
  ) -> PushlogWatchToday {
    PushlogWatchToday(
      owner: owner,
      day: day,
      reps: reps,
      marks: marks ?? Array(repeating: 90, count: reps),
      sets: sets,
      repsPerSet: sets == 0 ? 0 : 14,
      ahead: [
        PushlogWatchPlannedDay(day: "2026-12-25", sets: 3, repsPerSet: 14),
        PushlogWatchPlannedDay(day: "2026-12-28", sets: 3, repsPerSet: 15),
      ],
      kept: kept
    )
  }

  private func log(_ today: PushlogWatchToday) -> PushlogWatchLog {
    var log = PushlogWatchLog()
    log.hear(today, at: at(23))
    return log
  }

  private func day(
    _ log: PushlogWatchLog,
    on day: Int = 23,
    adding: Int = 0
  ) -> PushlogWatchDay {
    log.day(at: at(day), adding: adding, timeZone: harare)!
  }

  func testSaysNothingUntilThePhoneHas() {
    var log = PushlogWatchLog()
    XCTAssertNil(log.day(at: at(23), timeZone: harare))
    XCTAssertNil(log.add(10, at: at(23)))
    XCTAssertEqual(log, PushlogWatchLog())
  }

  func testCountsWhatIsKnownWhatIsWaitingAndWhatCanBeUndone() {
    var log = log(today(reps: 28))
    log.add(4, at: at(23))
    XCTAssertEqual(day(log).reps, 32)
    XCTAssertEqual(day(log).left, 10)
    XCTAssertEqual(day(log, adding: 10).reps, 42)
    XCTAssertTrue(day(log, adding: 10).isDone)
    // Added by hand, so with no depth.
    XCTAssertEqual(
      day(log).marks,
      Array(repeating: 90, count: 28) + Array(repeating: 0, count: 4)
    )
  }

  func testTurnsToTheNextDayWithoutThePhone() {
    var log = log(today(reps: 42))
    log.add(5, at: at(23))
    let rest = day(log, on: 24)
    XCTAssertEqual(rest.reps, 0)
    XCTAssertFalse(rest.isPlanned)
    XCTAssertEqual(rest.next?.day, "2026-12-25")

    let friday = day(log, on: 25)
    XCTAssertEqual(friday.target, 42)
    XCTAssertEqual(friday.reps, 0)
    XCTAssertEqual(friday.next?.day, "2026-12-28")
  }

  func testNeverShowsOnePersonsRepsToAnother() {
    var log = log(today())
    log.add(10, at: at(23))
    log.hear(today(owner: "maya"), at: at(23))
    XCTAssertEqual(day(log).reps, 0)
    XCTAssertTrue(log.entries.isEmpty)
  }

  func testPoursRepsIntoSetsHoweverTheyWereDone() {
    let day = day(log(today(reps: 20)))
    XCTAssertEqual((0..<3).map { day.marks(inSet: $0).count }, [14, 6, 0])
  }

  /// Whatever order things happen in, and however often the phone is told
  /// the same thing, the watch shows each rep once.
  func testShowsEveryRepExactlyOnceThroughAnyDelivery() {
    var random = SeededGenerator(seed: 20_261_223)
    for _ in 0..<400 {
      var log = log(today())
      var phone: [String: Int] = [:]
      var done = 0
      for _ in 0..<Int.random(in: 1..<25, using: &random) {
        switch Int.random(in: 0..<3, using: &random) {
        case 0:
          let reps = Int.random(in: 1..<30, using: &random)
          log.add(reps, at: at(23))
          done += reps
        case 1:
          // Some of what is waiting gets through, perhaps again.
          for entry in log.entries where Bool.random(using: &random) {
            phone[entry.id] = entry.reps
          }
        default:
          // The phone says how things stand.
          log.hear(
            today(reps: phone.values.reduce(0, +), kept: Array(phone.keys)),
            at: at(23)
          )
        }
        XCTAssertEqual(day(log).reps, done)
        XCTAssertEqual(day(log).marks.count, done)
      }
    }
  }

  func testFillsInForRepsThePhoneStoppedListing() {
    let marks = day(
      log(today(reps: 500, marks: Array(repeating: 80, count: 400)))
    ).marks
    XCTAssertEqual(marks.count, 500)
    XCTAssertEqual(Array(marks.dropFirst(400)), Array(repeating: 1, count: 100))
  }

  func testSurvivesBeingSentAndWrittenDown() throws {
    var random = SeededGenerator(seed: 7)
    for _ in 0..<200 {
      let reps = Int.random(in: 0..<90, using: &random)
      let day = today(
        reps: reps,
        marks: (0..<reps).map { _ in Int.random(in: 0...100, using: &random) },
        sets: Int.random(in: 0..<6, using: &random),
        kept: (0..<Int.random(in: 0..<5, using: &random)).map { _ in
          PushlogWatchEntry.newID()
        }
      )
      let sent = try JSONSerialization.jsonObject(
        with: JSONEncoder().encode(day)
      )
      XCTAssertEqual(PushlogWatchToday(sent), day)

      let entry = PushlogWatchEntry(
        reps: Int.random(in: 1..<1_000, using: &random),
        at: at(23),
        owner: "alex"
      )
      XCTAssertEqual(PushlogWatchEntry(entry.message), entry)

      var log = log(day)
      log.add(3, at: at(23))
      let kept = try JSONDecoder().decode(
        PushlogWatchLog.self,
        from: JSONEncoder().encode(log)
      )
      XCTAssertEqual(kept, log)
    }
  }

  func testRefusesWhatMakesNoSense() {
    XCTAssertNil(PushlogWatchToday(["day": "2026-12-23"]))
    XCTAssertNil(PushlogWatchToday(nil))
    XCTAssertNil(PushlogWatchEntry(["id": "a", "reps": 0, "at": 5]))
    XCTAssertNil(PushlogWatchEntry(["id": "", "reps": 5, "at": 5]))
    XCTAssertNil(PushlogWatchEntry(["id": "a", "reps": 5_000, "at": 5]))
  }

  func testReadsDaysTheSameWayWhateverCalendarTheWatchUses() {
    XCTAssertEqual(
      PushlogWatchLog.key(for: at(23, hour: 0), timeZone: harare),
      "2026-12-23"
    )
    XCTAssertEqual(
      PushlogWatchLog.date(of: "2026-12-23", timeZone: harare),
      at(23, hour: 0)
    )
    XCTAssertNil(PushlogWatchLog.date(of: "tomorrow", timeZone: harare))
  }
}
