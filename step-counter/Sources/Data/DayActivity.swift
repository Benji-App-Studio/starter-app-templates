import Foundation
import SwiftData

/// One calendar day of movement. Every chart, streak, award and challenge reads from these rows;
/// the motion sensors, Apple Health and the sample data all write into them.
@Model
final class DayActivity {
    /// Start of the day in the current calendar.
    @Attribute(.unique) var day: Date
    var steps: Int
    /// Meters.
    var distance: Double
    var floors: Int
    /// Steps per hour, 24 values.
    var hourly: [Int]
    var source: String

    init(day: Date, steps: Int = 0, distance: Double = 0, floors: Int = 0, hourly: [Int] = Array(repeating: 0, count: 24),
         source: ActivitySource) {
        self.day = day
        self.steps = steps
        self.distance = distance
        self.floors = floors
        self.hourly = hourly
        self.source = source.rawValue
    }

    /// Minutes spent moving, estimated from the hourly steps (about 100 steps a minute at a walk).
    var activeMinutes: Int {
        hourly.reduce(0) { $0 + min(60, $1 / 100) }
    }
}
