import Foundation

nonisolated struct WeekRate: Identifiable, Sendable {
    /// The Monday that starts the week.
    let start: Date
    /// Done ÷ scheduled for the week, or nil when nothing was scheduled.
    let rate: Double?

    var id: Date { start }
}
