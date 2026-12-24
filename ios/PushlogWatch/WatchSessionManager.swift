// Talks to the phone: what today looks like, reps added here, and the set
// being counted.

import Combine
import Foundation
import HealthKit
import WatchConnectivity
import WatchKit

private let appGroup = "group.za.co.codecraftsolutions.pushlog"

@MainActor
final class WatchSessionManager: NSObject, ObservableObject {

    /// Today as the phone last told it, and reps added here since.
    @Published private(set) var log = PushlogWatchLog()

    /// Reps just added, which can still be taken back.
    @Published private(set) var adding: Int = 0

    @Published private(set) var liveReps: Int = 0

    /// How deep each rep of this set went. See `PushlogWatchToday.marks`.
    @Published private(set) var liveMarks: [Int] = []

    /// Reps this set is meant to have. 0 when it is open.
    @Published private(set) var liveTarget: Int = 0
    @Published private(set) var isLiveActive: Bool = false
    @Published private(set) var isPaused: Bool = false
    @Published private(set) var currentHeartRate: Double = 0
    @Published private(set) var isAwaitingEffort: Bool = false
    @Published private(set) var effortScore: Int?

    /// Done was pressed, and the phone has not said it is saved yet.
    @Published private(set) var isSaving: Bool = false

    /// Long enough to notice a wrong button, and short enough that the phone
    /// never seems behind.
    static let timeToUndo: TimeInterval = 4

    private var liveElapsed: Double = 0

    weak var workoutManager: WatchWorkoutManager? {
        didSet {
            flushPendingStartIfPossible()
        }
    }

    private var activeSessionID: String?
    private var pendingStart: (sessionID: String, startedAt: Date)?
    private var pendingWorkoutConfiguration: HKWorkoutConfiguration?
    private var settling: Task<Void, Never>?
    private var waitingToSave: Task<Void, Never>?

    override init() {
        super.init()
        loadLog()
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
    }

    func handleWorkoutConfigurationLaunch(
        _ workoutConfiguration: HKWorkoutConfiguration? = nil
    ) {
        if let workoutConfiguration {
            pendingWorkoutConfiguration = workoutConfiguration
        }
        if WCSession.isSupported() {
            // applicationContext is what this Watch sent. Recovery needs the
            // latest context received from the companion iPhone.
            handleMessage(WCSession.default.receivedApplicationContext)
        }
        guard !isLiveActive else { return }
        requestSync()
    }

    func day(at now: Date) -> PushlogWatchDay? {
        log.day(at: now, adding: adding)
    }

    /// Shows at once, and goes to the phone a few seconds after the last tap
    /// unless it is taken back first.
    func add(_ reps: Int) {
        guard log.today != nil else { return }
        adding = min(adding + reps, PushlogWatchEntry.mostReps)
        WKInterfaceDevice.current().play(.click)
        settling?.cancel()
        settling = Task { [weak self] in
            try? await Task.sleep(for: .seconds(Self.timeToUndo))
            guard !Task.isCancelled else { return }
            self?.keepAdding()
        }
    }

    func undoAdding() {
        settling?.cancel()
        adding = 0
    }

    /// Too late to take back. Also when the wrist goes down, because the app
    /// may not be running when the time is up.
    func keepAdding() {
        settling?.cancel()
        guard adding > 0 else { return }
        log.add(adding)
        adding = 0
        saveLog()
        sendToPhone(
            ["type": "entries", "entries": log.entries.map(\.message)],
            queued: true,
            replyHandler: takeReply
        )
    }

    /// Asks for the latest, and hands over again anything the phone has not
    /// said it has.
    func requestSync() {
        sendToPhone(
            ["type": "requestSync", "entries": log.entries.map(\.message)],
            queued: true,
            replyHandler: takeReply
        )
    }

    private var takeReply: ([String: Any]) -> Void {
        { [weak self] reply in
            Task { @MainActor in
                self?.handleMessage(reply)
            }
        }
    }

    func sendMetrics(heartRate bpm: Double, activeCalories: Double, sampledAt: Date = Date()) {
        currentHeartRate = bpm

        var message: [String: Any] = [
            "type": "metrics",
            "bpm": bpm,
            "activeCalories": activeCalories,
            "sampledAtEpochMilliseconds": sampledAt.timeIntervalSince1970 * 1_000
        ]
        if let activeSessionID {
            message["sessionID"] = activeSessionID
        }

        if WCSession.isSupported(),
           WCSession.default.activationState == .activated {
            do {
                try WCSession.default.updateApplicationContext(message)
            } catch {
                NSLog(
                    "[Pushlog][Watch] Failed to publish metrics context: %@",
                    error.localizedDescription
                )
            }
        }

        sendToPhone(message, queued: false)
    }

    func togglePauseFromWatch() {
        guard let activeSessionID else { return }

        let nextPausedState = !isPaused
        isPaused = nextPausedState

        if nextPausedState {
            workoutManager?.pauseWorkout(sessionID: activeSessionID)
        } else {
            workoutManager?.resumeWorkout(sessionID: activeSessionID)
        }

        sendWatchControl(nextPausedState ? "pause" : "resume")
    }

    func requestEndFromWatch() {
        sendWatchControl("end")
    }

    /// Done. The same as pressing Save on the phone, which is where the set
    /// is kept.
    func saveFromWatch() {
        guard isAwaitingEffort, !isSaving else { return }
        isSaving = true
        sendWatchControl("save", effortScore: effortScore)
        // With no answer the button comes back, so it can be tried again.
        waitingToSave?.cancel()
        waitingToSave = Task { [weak self] in
            try? await Task.sleep(for: .seconds(8))
            guard !Task.isCancelled else { return }
            self?.isSaving = false
        }
    }

    func setEffort(_ score: Int) {
        guard let activeSessionID, (1...10).contains(score), score != effortScore else {
            return
        }
        effortScore = score
        sendToPhone(
            [
                "type": "effort",
                "sessionID": activeSessionID,
                "effortScore": score
            ],
            queued: true
        )
    }

    func notifyWorkoutStopped(sessionID: String) {
        sendToPhone(
            [
                "type": "workoutStopped",
                "sessionID": sessionID
            ],
            queued: true
        )
    }

    func notifyWorkoutSaved(sessionID: String) {
        sendToPhone(
            [
                "type": "workoutSaved",
                "sessionID": sessionID
            ],
            queued: true
        )
    }

    func notifyWorkoutFailed(sessionID: String?, reason: String) {
        var message: [String: Any] = [
            "type": "workoutFailed",
            "reason": reason
        ]
        if let sessionID {
            message["sessionID"] = sessionID
        }
        sendToPhone(message, queued: true)
    }

    private func loadLog() {
        guard
            let data = UserDefaults(suiteName: appGroup)?.data(forKey: Self.logKey),
            let log = try? JSONDecoder().decode(PushlogWatchLog.self, from: data)
        else { return }
        self.log = log
    }

    private func saveLog() {
        guard let data = try? JSONEncoder().encode(log) else { return }
        UserDefaults(suiteName: appGroup)?.set(data, forKey: Self.logKey)
    }

    private static let logKey = "log"

    private func handleMessage(_ message: [String: Any]) {
        guard let type = message["type"] as? String else { return }

        switch type {
        case "snapshot":
            applySnapshot(message)

        case "sessionStarted":
            guard
                let sessionID = PushlogWatchProtocol.sessionID(in: message)
            else { return }

            let startDate = (message["startedAt"] as? Double).map {
                Date(timeIntervalSinceReferenceDate: $0)
            } ?? Date()
            startLiveSession(sessionID: sessionID, startedAt: startDate)

        case "liveUpdate":
            guard matchesActiveSession(message), isLiveActive else { return }
            if let target = message["target"] as? Int { liveTarget = target }
            if let marks = message["marks"] as? [Int] { liveMarks = marks }
            if let elapsed = message["elapsed"] as? Double { liveElapsed = elapsed }
            if let reps = message["reps"] as? Int { countTo(reps) }
            if let paused = message["isPaused"] as? Bool, paused != isPaused {
                isPaused = paused
                applyWorkoutPauseState()
            }

        case "sessionStopped":
            guard
                matchesActiveSession(message),
                let sessionID = activeSessionID
            else { return }

            let reps = message["reps"] as? Int ?? liveReps
            let duration = message["duration"] as? Double ?? liveElapsed
            let endedAt = (message["endedAt"] as? Double).map {
                Date(timeIntervalSinceReferenceDate: $0)
            } ?? Date()

            liveElapsed = duration
            isLiveActive = false
            isPaused = false
            isAwaitingEffort = true
            workoutManager?.stopWorkout(
                sessionID: sessionID,
                reps: reps,
                duration: duration,
                endedAt: endedAt
            )

        case "sessionSave":
            guard matchesActiveSession(message), let sessionID = activeSessionID else { return }
            let reps = message["reps"] as? Int ?? liveReps
            let duration = message["duration"] as? Double ?? liveElapsed
            let endedAt = (message["endedAt"] as? Double).map {
                Date(timeIntervalSinceReferenceDate: $0)
            } ?? Date()
            let savedEffort = (message["effortScore"] as? NSNumber)?.intValue ?? effortScore
            workoutManager?.saveStoppedWorkout(
                sessionID: sessionID,
                reps: reps,
                duration: duration,
                endedAt: endedAt,
                effortScore: savedEffort
            )
            clearLiveState()

        case "sessionDiscard", "sessionCancelled":
            guard matchesActiveSession(message), let sessionID = activeSessionID else { return }
            workoutManager?.discardWorkout(sessionID: sessionID)
            clearLiveState()

        default:
            break
        }
    }

    /// The phone is on the floor, where nobody can feel it. The wrist says
    /// that a rep counted, and that the set is full.
    private func countTo(_ reps: Int) {
        let isMore = reps > liveReps
        liveReps = reps
        guard isMore else { return }
        WKInterfaceDevice.current().play(reps == liveTarget ? .success : .click)
    }

    private func applySnapshot(_ message: [String: Any]) {
        if let today = PushlogWatchToday(message["today"]) {
            log.hear(today)
            saveLog()
        } else if (message["signedOut"] as? Bool) == true {
            settling?.cancel()
            adding = 0
            log.forget()
            saveLog()
        }

        guard
            (message["activeSession"] as? Bool) == true,
            (message["requestedWatch"] as? Bool) == true,
            let sessionID = PushlogWatchProtocol.sessionID(in: message)
        else { return }

        let ownership = message["ownership"] as? String
        guard ownership != "stopped", ownership != "committed", ownership != "discarded" else { return }

        if let reps = message["reps"] as? Int { liveReps = reps }
        if let elapsed = message["elapsed"] as? Double { liveElapsed = elapsed }

        let startDate = (message["startedAt"] as? Double).map {
            Date(timeIntervalSinceReferenceDate: $0)
        } ?? Date().addingTimeInterval(-liveElapsed)

        startLiveSession(sessionID: sessionID, startedAt: startDate)
    }

    private func startLiveSession(sessionID: String, startedAt: Date) {
        guard let workoutManager else {
            pendingStart = (sessionID, startedAt)
            return
        }

        if activeSessionID == sessionID, isLiveActive {
            sendSessionAck(sessionID: sessionID, accepted: true)
            return
        }

        if let activeSessionID, activeSessionID != sessionID {
            workoutManager.discardWorkout(sessionID: activeSessionID)
        }

        keepAdding()
        activeSessionID = sessionID
        liveReps = 0
        liveMarks = []
        liveTarget = 0
        liveElapsed = 0
        isPaused = false
        isSaving = false
        isAwaitingEffort = false
        effortScore = nil

        let accepted = workoutManager.startWorkout(
            sessionID: sessionID,
            startDate: startedAt,
            configuration: pendingWorkoutConfiguration
        )
        if accepted {
            pendingWorkoutConfiguration = nil
        }
        isLiveActive = accepted
        sendSessionAck(sessionID: sessionID, accepted: accepted)
    }

    private func flushPendingStartIfPossible() {
        guard let pendingStart, workoutManager != nil else { return }
        self.pendingStart = nil
        startLiveSession(sessionID: pendingStart.sessionID, startedAt: pendingStart.startedAt)
    }

    private func applyWorkoutPauseState() {
        guard let activeSessionID else { return }
        if isPaused {
            workoutManager?.pauseWorkout(sessionID: activeSessionID)
        } else {
            workoutManager?.resumeWorkout(sessionID: activeSessionID)
        }
    }

    private func matchesActiveSession(_ message: [String: Any]) -> Bool {
        guard let activeSessionID else { return false }
        return PushlogWatchProtocol.matches(
            sessionID: activeSessionID,
            message: message
        )
    }

    private func sendSessionAck(sessionID: String, accepted: Bool) {
        sendToPhone(
            [
                "type": "sessionAck",
                "sessionID": sessionID,
                "accepted": accepted
            ],
            queued: true
        )
    }

    private func sendWatchControl(_ action: String, effortScore: Int? = nil) {
        guard let activeSessionID else { return }
        var message: [String: Any] = [
            "type": "watchControl",
            "sessionID": activeSessionID,
            "action": action
        ]
        if let effortScore {
            message["effortScore"] = effortScore
        }
        sendToPhone(message, queued: true)
    }

    private func sendToPhone(
        _ message: [String: Any],
        queued: Bool,
        replyHandler: (([String: Any]) -> Void)? = nil
    ) {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated else {
            session.activate()
            return
        }

        if session.isReachable {
            session.sendMessage(
                message,
                replyHandler: replyHandler,
                errorHandler: { error in
                    NSLog(
                        "[Pushlog][Watch] Immediate phone transfer failed: %@",
                        error.localizedDescription
                    )
                    if queued, session.activationState == .activated {
                        session.transferUserInfo(message)
                    }
                }
            )
        } else if queued {
            session.transferUserInfo(message)
        }
    }

    private func clearLiveState() {
        waitingToSave?.cancel()
        activeSessionID = nil
        pendingStart = nil
        isLiveActive = false
        isPaused = false
        isSaving = false
        liveReps = 0
        liveMarks = []
        liveTarget = 0
        liveElapsed = 0
        currentHeartRate = 0
        isAwaitingEffort = false
        effortScore = nil
    }
}

extension WatchSessionManager: WCSessionDelegate {

    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        if activationState == .activated {
            Task { @MainActor in
                self.requestSync()
                self.handleMessage(session.receivedApplicationContext)
            }
        } else if let error {
            NSLog(
                "[Pushlog][Watch] WCSession activation failed: %@",
                error.localizedDescription
            )
        }
    }

    nonisolated func session(
        _ session: WCSession,
        didReceiveMessage message: [String: Any]
    ) {
        Task { @MainActor in
            self.handleMessage(message)
        }
    }

    nonisolated func session(
        _ session: WCSession,
        didReceiveMessage message: [String: Any],
        replyHandler: @escaping ([String: Any]) -> Void
    ) {
        Task { @MainActor in
            self.handleMessage(message)
            replyHandler([:])
        }
    }

    nonisolated func session(
        _ session: WCSession,
        didReceiveApplicationContext applicationContext: [String: Any]
    ) {
        Task { @MainActor in
            self.handleMessage(applicationContext)
        }
    }

    nonisolated func session(
        _ session: WCSession,
        didReceiveUserInfo userInfo: [String: Any] = [:]
    ) {
        Task { @MainActor in
            self.handleMessage(userInfo)
        }
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        if session.isReachable {
            Task { @MainActor in
                self.requestSync()
            }
        }
    }
}

#if DEBUG
/// Opens a page that otherwise needs a phone and a set of push-ups, to look
/// at it on every size of watch and to take the store pictures.
/// Launch with `PUSHLOG_DEMO=today` in the environment, or any name below.
extension WatchSessionManager {
    static let demo = ProcessInfo.processInfo.environment["PUSHLOG_DEMO"]

    func showDemo(_ name: String) {
        let deep = [88, 93, 96, 91, 94, 90, 86, 89, 84, 87, 82, 85, 79, 80]
        let next = PushlogWatchPlannedDay(
            day: PushlogWatchLog.key(for: Date().addingTimeInterval(60 * 60 * 48)),
            sets: 3,
            repsPerSet: 14
        )
        func today(_ marks: [Int], sets: Int = 3, isLast: Bool = false) -> PushlogWatchToday {
            PushlogWatchToday(
                owner: "demo",
                day: PushlogWatchLog.key(for: Date()),
                reps: marks.count,
                marks: marks,
                sets: sets,
                repsPerSet: sets == 0 ? 0 : 14,
                ahead: isLast ? [] : [next]
            )
        }
        log = PushlogWatchLog()
        switch name {
        case "start": log.hear(today([]))
        case "done": log.hear(today(deep + deep + deep))
        case "rest": log.hear(today([], sets: 0))
        case "restReps": log.hear(today(deep, sets: 0))
        case "finished": log.hear(today([], sets: 0, isLast: true))
        case "undo":
            log.hear(today(deep + [92, 95, 90, 84]))
            adding = 10
        case "signedOut": break
        default: log.hear(today(deep + deep + [92, 95, 90, 84]))
        }
        guard ["live", "paused", "effort", "rated"].contains(name) else { return }
        activeSessionID = "demo"
        liveMarks = [92, 95, 93, 90, 94, 88, 86]
        liveReps = liveMarks.count
        liveTarget = 10
        currentHeartRate = 128
        isPaused = name == "paused"
        isLiveActive = name == "live" || name == "paused"
        isAwaitingEffort = !isLiveActive
        effortScore = name == "rated" ? 7 : nil
    }
}
#endif
