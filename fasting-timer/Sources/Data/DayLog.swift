import Foundation
import SwiftData

/// The water of one calendar day. Steps and habits come from an older version and are kept with the rest.
@Model
final class DayLog {
    /// `FastCalendar.dayNumber` of the day.
    @Attribute(.unique) var day: Int
    var waterMilliliters: Int
    var steps: Int
    /// Ids of habits that were ticked that day.
    var habits: [String]

    init(day: Int, waterMilliliters: Int = 0, steps: Int = 0, habits: [String] = []) {
        self.day = day
        self.waterMilliliters = waterMilliliters
        self.steps = steps
        self.habits = habits
    }
}
