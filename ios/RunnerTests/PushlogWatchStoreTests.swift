//
//  pushlog
//  PushlogWatchStoreTests.swift
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import XCTest
@testable import Runner

class PushlogWatchStoreTests: XCTestCase {
  private let suite = "pushlog.watch.tests"
  private var defaults: UserDefaults!

  override func setUp() {
    super.setUp()
    defaults = UserDefaults(suiteName: suite)
    defaults.removePersistentDomain(forName: suite)
  }

  override func tearDown() {
    defaults.removePersistentDomain(forName: suite)
    super.tearDown()
  }

  private func entry(_ id: String, reps: Int = 10) -> PushlogWatchEntry {
    PushlogWatchEntry(
      id: id,
      reps: reps,
      at: Date(timeIntervalSince1970: 1_800_000_000),
      owner: "alex"
    )
  }

  func testKeepsEntriesUntilTheLogHasThem() {
    let store = PushlogWatchStore(defaults: defaults)
    store.add([entry("a"), entry("b")])
    // The watch sends everything it is unsure about, every time.
    store.add([entry("a"), entry("b"), entry("c")])
    XCTAssertEqual(store.entries.map(\.id), ["a", "b", "c"])

    // A second one stands in for the app being closed and opened again.
    let reopened = PushlogWatchStore(defaults: defaults)
    XCTAssertEqual(reopened.entries, store.entries)

    reopened.remove(ids: ["a", "c", "never seen"])
    XCTAssertEqual(store.entries.map(\.id), ["b"])
  }

  func testOneDeliveryCannotHoldTheSameEntryTwice() {
    let store = PushlogWatchStore(defaults: defaults)
    store.add([entry("a"), entry("a", reps: 99)])
    XCTAssertEqual(store.entries, [entry("a")])
  }

  func testKeepsTodayForWhenTheAppIsClosed() {
    let store = PushlogWatchStore(defaults: defaults)
    XCTAssertNil(store.today)
    XCTAssertTrue(store.keep(today: ["day": "2026-12-23", "reps": 28]))
    XCTAssertEqual(store.today?["reps"] as? Int, 28)
    // Something the watch could not be sent is refused, not crashed on.
    XCTAssertFalse(store.keep(today: ["day": NSNull()]))
    XCTAssertEqual(store.today?["day"] as? String, "2026-12-23")
  }

  func testForgetsEverythingAboutSomeoneWhoSignsOut() {
    let store = PushlogWatchStore(defaults: defaults)
    XCTAssertTrue(store.keep(today: ["day": "2026-12-23"]))
    store.add([entry("a")])
    store.forget()
    XCTAssertNil(store.today)
    XCTAssertTrue(store.entries.isEmpty)
  }
}
