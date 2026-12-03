import Foundation
import SwiftData

/// One day's log for a habit: the value reached, a skip, and an optional memo.
@Model
final class Completion {
    /// Local calendar day as "YYYY-MM-DD".
    var day: String
    /// Count reached that day (glasses, minutes, times). A plain check sets it to the goal.
    var value: Int = 0
    /// Skipped days do not count against the streak.
    var skipped: Bool = false
    /// The goal when the day was logged, so raising a goal later leaves past days as they were.
    var goal: Int?
    var memo: String = ""
    var createdAt: Date
    var habit: Habit?

    init(day: String, value: Int = 0, skipped: Bool = false, goal: Int? = nil, createdAt: Date = .now) {
        self.day = day
        self.value = value
        self.skipped = skipped
        self.goal = goal
        self.createdAt = createdAt
    }
}
