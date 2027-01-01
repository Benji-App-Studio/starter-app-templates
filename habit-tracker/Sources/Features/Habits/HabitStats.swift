import Foundation

nonisolated struct HabitStats: Equatable, Sendable {
    /// Due days in a row that were done, ending today or yesterday.
    var currentStreak = 0
    var bestStreak = 0
    /// Done ÷ due over the last 30 days, 0…1.
    var rate30 = 0.0
    /// Every done day ever.
    var total = 0
}
