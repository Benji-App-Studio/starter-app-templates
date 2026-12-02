import Foundation

/// Named sets of weekdays (0 = Sunday) and how to say them.
nonisolated enum Weekdays {
    static let everyDay: Set<Int> = [0, 1, 2, 3, 4, 5, 6]
    static let workdays: Set<Int> = [1, 2, 3, 4, 5]
    static let weekends: Set<Int> = [0, 6]

    /// Monday-first order, as the app lays out a week.
    static let weekOrder = [1, 2, 3, 4, 5, 6, 0]

    /// "Mon", localized.
    static func short(_ day: Int) -> String {
        DayMath.calendar.shortWeekdaySymbols[day]
    }

    /// "M", localized.
    static func letter(_ day: Int) -> String {
        DayMath.calendar.veryShortWeekdaySymbols[day]
    }

    /// "Monday", localized.
    static func full(_ day: Int) -> String {
        DayMath.calendar.weekdaySymbols[day]
    }

    /// The scheduled days as a person would say them: "Every day", "Weekdays", or "Mon, Wed, Fri".
    static func describe(_ days: Set<Int>) -> String {
        if days == everyDay { return "Every day" }
        if days == workdays { return "Weekdays" }
        if days == weekends { return "Weekends" }
        return weekOrder.filter(days.contains).map(short).formatted(.list(type: .and, width: .narrow))
    }
}
