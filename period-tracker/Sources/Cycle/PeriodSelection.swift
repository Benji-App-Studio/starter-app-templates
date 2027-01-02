import Foundation

/// How a tap on a day changes the days of a period. On a marked day it takes the mark away. Beside a marked day it makes that
/// period one day longer. Anywhere else a new period starts with its usual length, up to today.
enum PeriodSelection {
    static func tap(_ day: Day, in days: Set<Day>, length: Int, today: Day) -> Set<Day> {
        guard day <= today else { return days }
        var result = days
        if result.remove(day) != nil { return result }
        result.insert(day)
        if days.contains(day - 1) || days.contains(day + 1) { return result }
        for next in (day + 1)..<(day + max(1, length)) where next <= today {
            // It does not grow into the period after it.
            if days.contains(next + 1) { break }
            result.insert(next)
        }
        return result
    }
}
