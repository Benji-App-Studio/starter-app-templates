import Foundation
import Observation
import SwiftData
import UIKit

/// The timer engine. It keeps the moment a phase ends, not a tick count, so it stays right when the
/// app is backgrounded or killed: on return, `settle()` compares the end time with the clock and
/// pays out whatever finished meanwhile. A pause moves the end time forward. With "keep baking" on,
/// the oven stays on past the end until the batch is taken out. In strict focus, leaving the app for
/// longer than the grace period burns the batch; locking the screen does not.
@Observable
final class FocusTimer {
    private(set) var state: TimerState {
        didSet {
            save()
            scheduleWake()
            follow()
        }
    }
    /// Counts breaks that ran to their end, so the room can say so.
    private(set) var breaksDone = 0

    @ObservationIgnored private let context: ModelContext
    @ObservationIgnored private let room: RoomStore
    @ObservationIgnored private let model: AppModel
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let ambience = AmbiencePlayer()
    @ObservationIgnored private var isPreviewing = false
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
        settle()
        scheduleWake()
        follow()
    }

    // MARK: Controls

    func startFocus(minutes: Int, tag: String?) async {
        await begin(.focus, minutes: minutes, tag: tag)
    }

    func startBreak(minutes: Int) async {
        await begin(.rest, minutes: minutes, tag: nil)
    }

    /// Holds the clock. Strict focus has no pause, and a batch that is done has nothing to hold.
    func pause(now: Date = .now) {
        guard var session = state.session, !session.isPaused, !session.isOvertime, now < session.endsAt,
              session.phase == .rest || !room.state.strict else { return }
        disarm(&session)
        session.pausedAt = now
        state = .running(session)
    }

    /// Carries on after a pause: the whole session moves forward by the time it was held.
    func resume(now: Date = .now) async {
        guard var session = state.session, let pausedAt = session.pausedAt else { return }
        let held = now.timeIntervalSince(pausedAt)
        session.startedAt += held
        session.endsAt += held
        session.pausedAt = nil
        state = .running(session)
        await arm()
    }

    /// Stops the running phase. A focus session stopped early burns; a break simply ends.
    func stop() {
        guard var session = state.session else { return }
        disarm(&session)
        state = session.phase == .focus ? .failed : .idle
    }

    /// Takes the batch out of an oven that stayed on past the end.
    func takeOut(now: Date = .now) {
        guard let session = state.session, session.isOvertime else { return }
        finish(session, at: now)
    }

    /// Takes back a focus session in its first seconds, before anything is in the oven. No penalty.
    func cancel(now: Date = .now) {
        guard var session = state.session, session.phase == .focus,
              now.timeIntervalSince(session.startedAt) < TimeInterval(Economy.cancelWindow) else { return }
        disarm(&session)
        state = .idle
    }

    /// Changes what the running session is for.
    func retag(_ tag: String?) {
        guard var session = state.session, session.phase == .focus else { return }
        session.tag = tag
        state = .running(session)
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
        if var session = state.session { disarm(&session) }
        state = .idle
    }

    /// Plays the background sound while its settings are open, and follows them as they change.
    func previewAmbience(_ on: Bool) {
        isPreviewing = on
        follow()
    }

    // MARK: Time

    /// Ends whatever is due. Idempotent: a second call finds nothing to do.
    func settle(now: Date = .now) {
        guard var session = state.session, !session.isPaused, now >= session.endsAt else { return }
        switch session.phase {
        case .rest:
            breaksDone += 1
            state = .idle
        case .focus:
            let limit = session.endsAt.addingTimeInterval(TimeInterval(Economy.extraLimit) * Economy.minute)
            if session.isOvertime || room.state.keepBaking {
                if now >= limit {
                    finish(session, at: limit)
                } else if !session.isOvertime {
                    session.isExtra = true
                    state = .running(session)
                }
            } else {
                finish(session, at: session.endsAt)
            }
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
        guard room.state.strict, let session = state.session, session.phase == .focus,
              !session.isPaused, !session.isOvertime, let leftAt, !lockedWhileAway else { return }
        if now.timeIntervalSince(leftAt) > TimeInterval(Economy.strictGrace.components.seconds) {
            stop()
        }
    }

    private func begin(_ phase: TimerPhase, minutes: Int, tag: String?) async {
        let start = Date.now
        let endsAt = start.addingTimeInterval(TimeInterval(minutes) * Economy.minute)
        state = .running(TimerSession(phase: phase, minutes: minutes, startedAt: start, endsAt: endsAt, tag: tag))
        await arm()
    }

    /// Pays out a batch and shows its result.
    private func finish(_ session: TimerSession, at end: Date) {
        let minutes = max(session.minutes, session.minutesBaked(at: end))
        let reward = Economy.reward(minutes: minutes, pro: model.entitled)
        room.earn(reward)
        context.insert(FocusSession(
            minutes: minutes, startedAt: session.startedAt, endedAt: end,
            cookies: reward.cookies, pies: reward.pies, tag: session.tag ?? ""
        ))
        try? context.save()
        state = .finished(minutes: minutes, reward: reward)
    }

    // MARK: Alerts

    /// Schedules the alerts for the running phase: its end, and a heads-up shortly before.
    private func arm() async {
        guard let session = state.session, room.state.alerts, await SessionAlerts.isAuthorized() else { return }
        let name = room.petName.capitalized
        let end = await SessionAlerts.schedule(session.phase == .focus ? .batchDone : .breakOver, name: name, at: session.endsAt)
        var soon: String?
        if session.phase == .focus, session.minutes >= Economy.headsUpFrom {
            let date = session.endsAt.addingTimeInterval(-TimeInterval(Economy.headsUp) * Economy.minute)
            soon = await SessionAlerts.schedule(.nearlyDone, name: name, at: date)
        }
        // Attach the ids only if this exact run is still going; otherwise the alerts are stale.
        if var current = state.session, current.endsAt == session.endsAt, !current.isPaused {
            current.notificationID = end
            current.soonNotificationID = soon
            state = .running(current)
        } else {
            SessionAlerts.cancel(end)
            SessionAlerts.cancel(soon)
        }
    }

    private func disarm(_ session: inout TimerSession) {
        SessionAlerts.cancel(session.notificationID)
        SessionAlerts.cancel(session.soonNotificationID)
        session.notificationID = nil
        session.soonNotificationID = nil
    }

    /// Sleeps until the running phase is due, then settles it. Replaced on every state change.
    private func scheduleWake() {
        wake?.cancel()
        guard let session = state.session, !session.isPaused else { return }
        let extra = session.isOvertime ? TimeInterval(Economy.extraLimit) * Economy.minute : 0
        let due = session.endsAt.addingTimeInterval(extra)
        wake = Task { [weak self] in
            let delay = max(0, due.timeIntervalSinceNow)
            try? await Task.sleep(for: .seconds(delay))
            guard !Task.isCancelled else { return }
            self?.settle()
        }
    }

    /// The background sound and the Lock Screen timer follow the state.
    private func follow() {
        let bakes = state.session.map { $0.phase == .focus && !$0.isPaused } ?? false
        ambience.play(bakes || isPreviewing ? room.state.ambience : .off, volume: room.state.ambienceVolume)
        FocusActivity.sync(state.session, name: room.petName, look: room.skin.id, keepsBaking: room.state.keepBaking)
    }

    private func save() {
        if let data = try? JSONEncoder().encode(state) {
            defaults.set(data, forKey: Self.key)
        }
    }
}
