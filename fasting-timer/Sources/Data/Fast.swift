import Foundation
import SwiftData

/// One fast. `endedAt` is nil while it runs; only one fast runs at a time.
@Model
final class Fast {
    /// The plan's id, e.g. "16:8".
    var protocolID: String
    /// Snapshot of the plan's fasting hours when the fast was logged.
    var goalHours: Int
    var startedAt: Date
    var endedAt: Date?
    /// "How do you feel?" from the summary after a fast: 1 (bad) to 5 (great), nil when skipped.
    var mood: Int?

    init(protocolID: String, goalHours: Int, startedAt: Date, endedAt: Date? = nil) {
        self.protocolID = protocolID
        self.goalHours = goalHours
        self.startedAt = startedAt
        self.endedAt = endedAt
    }

    var isRunning: Bool { endedAt == nil }

    var goalInterval: TimeInterval { TimeInterval(goalHours) * 3600 }

    /// When the goal is (or was) reached.
    var goalDate: Date { startedAt.addingTimeInterval(goalInterval) }

    /// Elapsed time; a running fast is measured up to `now`.
    func duration(at now: Date) -> TimeInterval {
        max(0, (endedAt ?? now).timeIntervalSince(startedAt))
    }

    func isGoalReached(at now: Date) -> Bool {
        duration(at: now) >= goalInterval
    }

    /// 0...1 of the goal (stays at 1 past it).
    func progress(at now: Date) -> Double {
        min(duration(at: now) / goalInterval, 1)
    }
}
