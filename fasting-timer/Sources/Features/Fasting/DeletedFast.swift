import Foundation

/// A copy of a fast that was just deleted, so that Undo can put it back.
struct DeletedFast: Equatable {
    let protocolID: String
    let goalHours: Int
    let startedAt: Date
    let endedAt: Date?
    let mood: Int?

    init(_ fast: Fast) {
        protocolID = fast.protocolID
        goalHours = fast.goalHours
        startedAt = fast.startedAt
        endedAt = fast.endedAt
        mood = fast.mood
    }

    func restored() -> Fast {
        let fast = Fast(protocolID: protocolID, goalHours: goalHours, startedAt: startedAt, endedAt: endedAt)
        fast.mood = mood
        return fast
    }
}
