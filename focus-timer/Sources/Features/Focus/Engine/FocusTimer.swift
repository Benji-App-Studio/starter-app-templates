import Foundation
import Observation
import SwiftData
import UIKit

/// The timer engine. It keeps the moment a phase ends, not a tick count, so it stays right when the
/// app is backgrounded or killed: on return, `settle()` compares the end time with the clock and
/// pays out whatever finished meanwhile. In strict focus, leaving the app for longer than the
/// grace period burns the batch; locking the screen does not.
@Observable
final class FocusTimer {
    private(set) var state: TimerState {
        didSet {
            save()
            scheduleWake()
        }
    }

    @ObservationIgnored private let context: ModelContext
    @ObservationIgnored private let room: RoomStore
    @ObservationIgnored private let model: AppModel
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private var wake: Task<Void, Never>?
    @ObservationIgnored private var leftAt: Date?
    @ObservationIgnored private var lockedWhileAway = false
    @ObservationIgnored private var lockObserver: (any NSObjectProtocol)?
    private static let key = "focus.timer"

    init(context: ModelContext, room: RoomStore, model: AppModel, defaults: UserDefaults = .standard) {
        self.context = context
        self.room = room
        self.model = model
        self.defaults = defaults
        if let data = defaults.data(forKey: Self.key),
           let saved = try? JSONDecoder().decode(TimerState.self, from: data) {
            state = saved
        } else {
            state = .idle
        }
        // With a passcode, protected data goes away when the screen locks: that is not leaving.
        lockObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.protectedDataWillBecomeUnavailableNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.lockedWhileAway = true }
        }
        scheduleWake()
        settle()
    }

    func startFocus(minutes: Int) async {
        await begin(.focus, minutes: minutes)
    }

    func startBreak(minutes: Int) async {
        await begin(.rest, minutes: minutes)
    }

    /// Stops the running phase. A focus session stopped early burns; a break simply ends.
    func stop() {
        guard let session = state.session else { return }
        SessionAlerts.cancel(session.notificationID)
        state = session.phase == .focus ? .failed : .idle
    }

    /// Takes back a focus session in its first seconds, before anything is in the oven. No penalty.
    func cancel(now: Date = .now) {
        guard let session = state.session, session.phase == .focus,
              now.timeIntervalSince(session.startedAt) < TimeInterval(Economy.cancelWindow) else { return }
        SessionAlerts.cancel(session.notificationID)
        state = .idle
    }

    /// Back to idle after the result card is dismissed.
    func acknowledge() {
        switch state {
        case .finished, .failed: state = .idle
        case .idle, .running: break
        }
    }

    /// Clears everything without a result. Used by Delete data and Reset app.
    func reset() {
        SessionAlerts.cancel(state.session?.notificationID)
        state = .idle
    }

    /// Pays out a finished phase. Idempotent: a second call finds nothing due.
    func settle(now: Date = .now) {
        guard let session = state.session, now >= session.endsAt else { return }
        switch session.phase {
        case .rest:
            state = .idle
        case .focus:
            let reward = Economy.reward(minutes: session.minutes, pro: model.entitled)
            room.earn(reward)
            context.insert(FocusSession(
                minutes: session.minutes, startedAt: session.startedAt, endedAt: session.endsAt,
                cookies: reward.cookies, pies: reward.pies
            ))
            try? context.save()
            state = .finished(minutes: session.minutes, reward: reward)
        }
    }

    /// The app went to the background.
    func appLeft(now: Date = .now) {
        guard state.isFocusing else { return }
        leftAt = now
        lockedWhileAway = false
    }

    /// The app is active again: settle first, then let strict focus judge the time away.
    func appReturned(now: Date = .now) {
        settle(now: now)
        defer { leftAt = nil }
        guard room.state.strict, state.isFocusing, let leftAt, !lockedWhileAway else { return }
        if now.timeIntervalSince(leftAt) > TimeInterval(Economy.strictGrace.components.seconds) {
            stop()
        }
    }

    private func begin(_ phase: TimerPhase, minutes: Int) async {
        let start = Date.now
        let endsAt = start.addingTimeInterval(TimeInterval(minutes * 60))
        state = .running(TimerSession(phase: phase, minutes: minutes, startedAt: start, endsAt: endsAt))
        guard room.state.alerts, await SessionAlerts.isAuthorized() else { return }
        let id = await SessionAlerts.schedule(phase, name: room.petName.capitalized, at: endsAt)
        // Attach the id only if this exact run is still going; otherwise the alert is stale.
        if var current = state.session, current.endsAt == endsAt {
            current.notificationID = id
            state = .running(current)
        } else {
            SessionAlerts.cancel(id)
        }
    }

    /// Sleeps until the running phase is due, then settles it. Replaced on every state change.
    private func scheduleWake() {
        wake?.cancel()
        guard let endsAt = state.session?.endsAt else { return }
        wake = Task { [weak self] in
            let delay = max(0, endsAt.timeIntervalSinceNow)
            try? await Task.sleep(for: .seconds(delay))
            guard !Task.isCancelled else { return }
            self?.settle()
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(state) {
            defaults.set(data, forKey: Self.key)
        }
    }
}
