import Foundation

/// Rally's hearts rule, worked out from the workout history each time it is shown.
///
/// You start every calendar month with three hearts. Each of your workout days that passes without
/// a workout costs one heart. Missing a workout day with no hearts left ends the streak: it goes
/// back to zero and the hearts refill. Days that are not workout days never cost anything, and
/// today only counts once it is over. The streak is the number of days with a workout since it
/// last ended.
struct Streak: Equatable {
    static let heartsPerMonth = 3

    var days = 0
    var best = 0
    var hearts = heartsPerMonth
    /// Workout days missed this month, newest first, for the calendar.
    var missedThisMonth: [Date] = []

    static func compute(workoutDates: [Date], workoutDays: Set<Int>, now: Date = .now,
                        calendar: Calendar = .current) -> Streak {
        let done = Set(workoutDates.map { calendar.startOfDay(for: $0) })
        let today = calendar.startOfDay(for: now)
        guard let first = done.min() else { return Streak() }

        var result = Streak()
        var month = calendar.component(.month, from: first)
        var day = first
        while day <= today {
            let dayMonth = calendar.component(.month, from: day)
            if dayMonth != month {
                month = dayMonth
                result.hearts = heartsPerMonth
                result.missedThisMonth = []
            }
            if done.contains(day) {
                result.days += 1
                result.best = max(result.best, result.days)
            } else if day < today, workoutDays.contains(calendar.component(.weekday, from: day)) {
                result.missedThisMonth.insert(day, at: 0)
                if result.hearts > 0 {
                    result.hearts -= 1
                } else {
                    result.days = 0
                    result.hearts = heartsPerMonth
                }
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        return result
    }
}
