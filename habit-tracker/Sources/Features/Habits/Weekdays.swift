import Foundation

/// Named sets of weekdays (0 = Sunday) and how to say them.
nonisolated enum Weekdays {
    static let everyDay: Set<Int> = [0, 1, 2, 3, 4, 5, 6]
    static let workdays: Set<Int> = [1, 2, 3, 4, 5]
    static let weekends: Set<Int> = [0, 6]

    /// The day a week starts on, by the phone's region: 0 = Sunday, 1 = Monday, 6 = Saturday.
    static var first: Int { Calendar.current.firstWeekday - 1 }

    /// The seven weekdays as a week is laid out here.
    static var weekOrder: [Int] { (0..<7).map { (first + $0) % 7 } }

    /// "Mon", localized.
    static func short(_ day: Int) -> String { Day.calendar.shortStandaloneWeekdaySymbols[day] }

    /// "M", localized.
    static func letter(_ day: Int) -> String { Day.calendar.veryShortStandaloneWeekdaySymbols[day] }

    /// "Monday", localized.
    static func full(_ day: Int) -> String { Day.calendar.standaloneWeekdaySymbols[day] }

    /// The days as a person would say them: "Every day", "Weekdays", or "Mon, Wed, Fri".
    static func describe(_ days: Set<Int>) -> String {
        if days == everyDay { return "Every day" }
        if days == workdays { return "Weekdays" }
        if days == weekends { return "Weekends" }
        return weekOrder.filter(days.contains).map(short).formatted(.list(type: .and, width: .narrow))
    }
}
