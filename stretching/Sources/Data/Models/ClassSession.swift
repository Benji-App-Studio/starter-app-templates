import Foundation
import SwiftData

/// One finished (or partly finished) class. Activity, points, streaks and program progress all
/// come from these.
@Model
final class ClassSession {
    var id = UUID()
    var classID = ""
    var title = ""
    var startedAt = Date.now
    var endedAt = Date.now
    /// Time spent stretching, pauses excluded.
    var seconds = 0
    var points = 0
    var calories = 0
    /// Set when the class was a program day.
    var programID: String?
    var programDay: Int?
    var savedToHealth = false

    init(classID: String, title: String, startedAt: Date, endedAt: Date, seconds: Int, points: Int, calories: Int,
         programID: String? = nil, programDay: Int? = nil) {
        self.classID = classID
        self.title = title
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.seconds = seconds
        self.points = points
        self.calories = calories
        self.programID = programID
        self.programDay = programDay
    }

    /// Whole minutes, at least one. Rows, totals, the finish page and the points all use this one
    /// rule, so they always agree ("one point per minute stretched").
    static func minutes(for seconds: Int) -> Int {
        max(1, Int((Double(seconds) / 60).rounded()))
    }

    var minutes: Int { Self.minutes(for: seconds) }
}
