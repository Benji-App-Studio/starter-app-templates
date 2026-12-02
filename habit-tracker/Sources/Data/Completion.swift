import Foundation
import SwiftData

/// One check-in: a habit marked done on a calendar day.
@Model
final class Completion {
    /// Local calendar day as "YYYY-MM-DD".
    var day: String
    var createdAt: Date
    var habit: Habit?

    init(day: String, createdAt: Date = .now) {
        self.day = day
        self.createdAt = createdAt
    }
}
