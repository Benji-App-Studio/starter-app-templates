import Foundation

/// Streak math, matching the RN app.
enum Streak {
    /// Consecutive days ending today, or yesterday if today is not logged yet.
    static func current(days: Set<String>, today: String) -> Int {
        var cursor = days.contains(today) ? today : DayKey.adding(-1, to: today)
        var streak = 0
        while days.contains(cursor) {
            streak += 1
            cursor = DayKey.adding(-1, to: cursor)
        }
        return streak
    }

    /// Longest run of consecutive days in an ascending list.
    static func longest(daysAscending: [String]) -> Int {
        var best = 0
        var run = 0
        var previous: String?
        for day in daysAscending {
            run = previous.map { DayKey.adding(1, to: $0) == day } == true ? run + 1 : 1
            best = max(best, run)
            previous = day
        }
        return best
    }
}
