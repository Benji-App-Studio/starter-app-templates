import Foundation

/// A copy of a fast just deleted, kept for a few seconds so Undo can put it back.
struct DeletedFast: Identifiable, Equatable {
    let id = UUID()
    let protocolID: String
    let goalHours: Int
    let startedAt: Date
    let endedAt: Date?

    init(_ fast: Fast) {
        protocolID = fast.protocolID
        goalHours = fast.goalHours
        startedAt = fast.startedAt
        endedAt = fast.endedAt
    }

    func duration(at now: Date) -> TimeInterval {
        max(0, (endedAt ?? now).timeIntervalSince(startedAt))
    }

    func restored() -> Fast {
        Fast(protocolID: protocolID, goalHours: goalHours, startedAt: startedAt, endedAt: endedAt)
    }
}
