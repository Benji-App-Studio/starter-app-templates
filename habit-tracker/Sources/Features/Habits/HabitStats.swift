import Foundation

nonisolated struct HabitStats: Equatable, Sendable {
    /// Scheduled days in a row that were done, ending today or yesterday.
    var currentStreak = 0
    var bestStreak = 0
    /// Done ÷ scheduled over the last 30 days, 0…1.
    var rate30 = 0.0
    /// Every check-in ever.
    var total = 0
}
