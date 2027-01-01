import Foundation

nonisolated struct WeekRate: Identifiable, Sendable {
    /// The day that starts the week.
    let start: Day
    /// Done ÷ due for the week, or nil when nothing was due.
    let rate: Double?

    var id: Day { start }
}
