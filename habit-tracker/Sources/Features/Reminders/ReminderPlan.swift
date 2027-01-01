import Foundation

/// The parts of a habit a reminder needs, as a plain value for async work.
nonisolated struct ReminderPlan: Equatable, Sendable {
    let habitID: UUID
    let name: String
    let days: Set<Int>
    let time: ClockTime?
    /// Done or skipped today, so today's reminder has nothing left to say.
    let isSettledToday: Bool
}
