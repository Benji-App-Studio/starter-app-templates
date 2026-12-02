import Foundation

/// Days in a row with a completed fast. A day counts when a fast reached its goal and ended on it.
struct Streaks: Equatable {
    /// Counting today or yesterday as the latest day.
    let current: Int
    let longest: Int

    init(fasts: [Fast], now: Date) {
        let days = Set(fasts.compactMap { fast -> Int? in
            guard let endedAt = fast.endedAt, fast.isGoalReached(at: now) else { return nil }
            return FastCalendar.dayNumber(endedAt)
        })
        guard !days.isEmpty else {
            current = 0
            longest = 0
            return
        }

        let sorted = days.sorted()
        var longest = 1
        var run = 1
        for (previous, day) in zip(sorted, sorted.dropFirst()) {
            run = day - previous == 1 ? run + 1 : 1
            longest = max(longest, run)
        }

        let today = FastCalendar.dayNumber(now)
        var cursor: Int? = days.contains(today) ? today : days.contains(today - 1) ? today - 1 : nil
        var current = 0
        while let day = cursor, days.contains(day) {
            current += 1
            cursor = day - 1
        }
        self.current = current
        self.longest = longest
    }
}
