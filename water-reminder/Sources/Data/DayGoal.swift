import Foundation
import SwiftData

/// The goal that applied on a day, written whenever a drink is logged, so History keeps the right
/// "goal reached" marks after the goal changes.
@Model
final class DayGoal {
    @Attribute(.unique) var day: String
    var goalMl: Int

    init(day: String, goalMl: Int) {
        self.day = day
        self.goalMl = goalMl
    }
}
