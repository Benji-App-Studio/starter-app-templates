import Foundation
import SwiftData

/// A day the person practiced: read a few lines in the feed or finished a practice session.
@Model
final class PracticeDay {
    /// Start of the day in the current calendar.
    var day: Date
    /// Lines read that day.
    var lines: Int

    init(day: Date, lines: Int = 0) {
        self.day = day
        self.lines = lines
    }

    /// Lines to read before a day counts toward the streak.
    static let linesForADay = 3
}
