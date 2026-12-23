import Foundation
import SwiftData

/// A day on which every game of the daily workout was finished. Streaks count these.
@Model
final class WorkoutDay {
    /// Start of the calendar day.
    var day: Date = Date.now
    var completedAt: Date = Date.now
    var games: Int = 0

    init(day: Date, completedAt: Date = .now, games: Int) {
        self.day = Calendar.current.startOfDay(for: day)
        self.completedAt = completedAt
        self.games = games
    }
}
