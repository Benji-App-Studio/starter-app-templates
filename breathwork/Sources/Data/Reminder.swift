import Foundation
import SwiftData

/// A repeating local notification at a time of day on chosen weekdays.
@Model
final class Reminder {
    var hour: Int
    var minute: Int
    /// Calendar weekdays, 1 = Sunday … 7 = Saturday.
    var weekdays: [Int]
    /// The exercise to suggest; nil means the daily breath.
    var exerciseID: String?
    var isOn: Bool
    var created: Date
    /// Names the notifications of this reminder. Reminders from before this was saved get theirs when
    /// they are planned the next time.
    var uid: String?

    init(hour: Int, minute: Int, weekdays: [Int] = Array(1...7), exerciseID: String? = nil, isOn: Bool = true) {
        self.hour = hour
        self.minute = minute
        self.weekdays = weekdays
        self.exerciseID = exerciseID
        self.isOn = isOn
        created = .now
        uid = UUID().uuidString
    }

    var time: Date {
        Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: .now) ?? .now
    }

    /// "Every day", "Weekdays" or "Mon, Wed, Fri".
    var daysText: String {
        let set = Set(weekdays)
        if set.count == 7 { return "Every day" }
        if set == [2, 3, 4, 5, 6] { return "Weekdays" }
        if set == [1, 7] { return "Weekends" }
        let symbols = Calendar.current.shortWeekdaySymbols
        return weekdays.sorted().map { symbols[$0 - 1] }.joined(separator: ", ")
    }
}
