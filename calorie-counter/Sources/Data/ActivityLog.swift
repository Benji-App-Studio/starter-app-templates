import Foundation
import SwiftData

/// An activity added by hand on the Journal, with its estimated calories burned.
@Model
final class ActivityLog {
    var day: Int
    var name: String
    var minutes: Int
    var calories: Int
    var createdAt: Date

    init(day: Int, name: String, minutes: Int, calories: Int, createdAt: Date = .now) {
        self.day = day
        self.name = name
        self.minutes = minutes
        self.calories = calories
        self.createdAt = createdAt
    }
}
