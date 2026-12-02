import Foundation

/// A copy of a session just deleted, kept for a few seconds so Undo can put it back.
struct DeletedSession: Identifiable, Equatable {
    let id = UUID()
    let label: String
    let minutes: Int
    let startedAt: Date
    let endedAt: Date

    init(_ session: FocusSession) {
        label = session.label
        minutes = session.minutes
        startedAt = session.startedAt
        endedAt = session.endedAt
    }

    func restored() -> FocusSession {
        FocusSession(label: label, minutes: minutes, startedAt: startedAt, endedAt: endedAt)
    }
}
