import Foundation
import Observation

/// A countdown that survives pauses. Time is measured from dates, not ticks, so it stays right
/// when the app is in the background.
@Observable
final class SessionClock {
    let length: TimeInterval
    private(set) var startedAt: Date?
    private var banked: TimeInterval = 0
    private(set) var isFinished = false

    init(length: TimeInterval) {
        self.length = length
    }

    var isRunning: Bool { startedAt != nil }

    func elapsed(at now: Date) -> TimeInterval {
        min(length, banked + (startedAt.map { now.timeIntervalSince($0) } ?? 0))
    }

    var elapsed: TimeInterval { elapsed(at: .now) }

    func remaining(at now: Date) -> TimeInterval { length - elapsed(at: now) }

    func start() {
        guard startedAt == nil, !isFinished else { return }
        startedAt = .now
    }

    func pause() {
        guard let startedAt else { return }
        banked += Date.now.timeIntervalSince(startedAt)
        self.startedAt = nil
    }

    /// Called by the view every second; flips `isFinished` when time is up.
    func check(at now: Date) {
        if !isFinished, elapsed(at: now) >= length {
            pause()
            isFinished = true
        }
    }
}
