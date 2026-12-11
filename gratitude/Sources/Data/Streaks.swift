import Foundation

/// Streak numbers worked out from entry dates every time, so back-dated entries and deletes stay right.
struct Streaks: Equatable {
    let current: Int
    let best: Int
    let totalEntries: Int
    let totalDays: Int
    /// Start-of-day dates that have at least one entry.
    let days: Set<Date>

    init(dates: [Date], calendar: Calendar = .current, now: Date = .now) {
        let days = Set(dates.map { calendar.startOfDay(for: $0) })
        self.days = days
        totalEntries = dates.count
        totalDays = days.count

        var best = 0
        var run = 0
        var previous: Date?
        for day in days.sorted() {
            if let previous, calendar.dateComponents([.day], from: previous, to: day).day == 1 {
                run += 1
            } else {
                run = 1
            }
            best = max(best, run)
            previous = day
        }
        self.best = best

        // The streak survives until the end of the day after the last entry.
        let today = calendar.startOfDay(for: now)
        var cursor = days.contains(today) ? today : calendar.date(byAdding: .day, value: -1, to: today) ?? today
        var current = 0
        while days.contains(cursor) {
            current += 1
            cursor = calendar.date(byAdding: .day, value: -1, to: cursor) ?? cursor
        }
        self.current = current
    }
}
