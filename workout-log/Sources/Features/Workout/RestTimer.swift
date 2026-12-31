import Foundation
import Observation

/// The rest countdown, keyed on a wall-clock end time so it stays right if the app is busy or in the
/// background for a moment. After a skip it keeps its last look, so the dock leaves as it was.
@Observable
final class RestTimer {
    private(set) var endsAt: Date?
    private(set) var total: TimeInterval = 0
    /// True from zero until the panel goes away ("Go").
    private(set) var isDone = false
    /// Bumped when the clock reaches zero, for the success haptic.
    private(set) var finishCount = 0
    /// True while the dock is up: from the start of the rest to the skip or "Go".
    private(set) var isRunning = false

    func remaining(at date: Date) -> TimeInterval {
        guard let endsAt else { return 0 }
        return max(0, endsAt.timeIntervalSince(date))
    }

    /// How full the drain bar is, 1 → 0.
    func fraction(at date: Date) -> Double {
        guard total > 0 else { return 0 }
        return min(1, remaining(at: date) / total)
    }

    func start(seconds: Int) {
        isRunning = true
        isDone = false
        total = TimeInterval(seconds)
        endsAt = Date.now.addingTimeInterval(total)
    }

    /// Adds or removes seconds from the running clock; never below now.
    func adjust(by seconds: Int) {
        guard let endsAt, isRunning, !isDone else { return }
        let next = max(Date.now, endsAt.addingTimeInterval(TimeInterval(seconds)))
        total = max(1, total + TimeInterval(seconds))
        self.endsAt = next
    }

    func markDone() {
        guard isRunning, !isDone else { return }
        isDone = true
        finishCount += 1
    }

    func skip() {
        isRunning = false
    }
}
