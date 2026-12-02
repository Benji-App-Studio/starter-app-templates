import Foundation
import Observation
import SwiftData

/// The timer engine. It keeps the moment a phase ends, not a tick count, so it stays right when the
/// app is backgrounded or killed: on return, `settle()` compares the end time with the clock and
/// records whatever finished meanwhile. `settle()` runs at launch, when the app becomes active and
/// when the phase is due.
@Observable
final class FocusTimer {
    private(set) var state: TimerState {
        didSet {
            save()
            scheduleWake()
        }
    }

    /// True when the last finished session could not be written to disk. It stays in the context
    /// and is written with the next save; the Done screen says so instead of claiming it is saved.
    private(set) var lastSaveFailed = false

    @ObservationIgnored private let context: ModelContext
    @ObservationIgnored private let preferences: FocusPreferences
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private var wake: Task<Void, Never>?
    private static let key = "focus.timer"

    init(context: ModelContext, preferences: FocusPreferences, defaults: UserDefaults = .standard) {
        self.context = context
        self.preferences = preferences
        self.defaults = defaults
        if let data = defaults.data(forKey: Self.key),
           let saved = try? JSONDecoder().decode(TimerState.self, from: data) {
            state = saved
        } else {
            state = .idle
        }
        scheduleWake()
        settle()
    }

    func start(label: String, minutes: Int) async {
        let active = ActivePhase(phase: .focus, label: label, minutes: minutes, startedAt: .now)
        await begin(active, remaining: TimeInterval(minutes * 60))
    }

    func startBreak() async {
        guard case .done(let label, _, let breakMinutes) = state else { return }
        let active = ActivePhase(phase: .rest, label: label, minutes: breakMinutes, startedAt: .now)
        await begin(active, remaining: TimeInterval(breakMinutes * 60))
    }

    func pause() {
        guard case .running(let active, let endsAt, let notificationID) = state else { return }
        SessionAlerts.cancel(notificationID)
        state = .paused(active, remaining: max(0, endsAt.timeIntervalSinceNow))
    }

    func resume() async {
        guard case .paused(let active, let remaining) = state else { return }
        await begin(active, remaining: remaining)
    }

    /// Abandons the running phase. A focus session ended early is not saved.
    func stop() {
        if case .running(_, _, let notificationID) = state {
            SessionAlerts.cancel(notificationID)
        }
        state = .idle
    }

    /// Records a finished phase. Idempotent: a second call finds nothing due.
    func settle(now: Date = .now) {
        guard case .running(let active, let endsAt, _) = state, now >= endsAt else { return }
        switch active.phase {
        case .rest:
            state = .idle
        case .focus:
            state = .done(label: active.label, minutes: active.minutes, breakMinutes: preferences.settings.breakMinutes)
            context.insert(FocusSession(label: active.label, minutes: active.minutes, startedAt: active.startedAt, endedAt: endsAt))
            do {
                try context.save()
                lastSaveFailed = false
            } catch {
                lastSaveFailed = true
            }
        }
    }

    private func begin(_ active: ActivePhase, remaining: TimeInterval) async {
        let endsAt = Date.now.addingTimeInterval(remaining)
        state = .running(active, endsAt: endsAt, notificationID: nil)
        guard preferences.settings.alerts, await SessionAlerts.isAuthorized() else { return }
        let id = await SessionAlerts.schedule(active.phase, label: active.label, at: endsAt)
        // Attach the id only if this exact run is still going; otherwise the alert is stale.
        if case .running(let current, let currentEnd, _) = state, currentEnd == endsAt {
            state = .running(current, endsAt: currentEnd, notificationID: id)
        } else {
            SessionAlerts.cancel(id)
        }
    }

    /// Sleeps until the running phase is due, then settles it. Replaced on every state change.
    private func scheduleWake() {
        wake?.cancel()
        guard case .running(_, let endsAt, _) = state else { return }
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
