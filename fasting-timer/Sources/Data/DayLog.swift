import Foundation
import SwiftData

/// Water, steps and the healthy-habit checks for one calendar day.
@Model
final class DayLog {
    /// `FastCalendar.dayNumber` of the day.
    @Attribute(.unique) var day: Int
    var waterMilliliters: Int
    var steps: Int
    /// Ids of `HabitsConfig` habits done that day.
    var habits: [String]

    init(day: Int, waterMilliliters: Int = 0, steps: Int = 0, habits: [String] = []) {
        self.day = day
        self.waterMilliliters = waterMilliliters
        self.steps = steps
        self.habits = habits
    }
}
