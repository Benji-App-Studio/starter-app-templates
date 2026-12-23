import Foundation

/// Day-based counts from review dates. Pure, so it is easy to reason about.
struct Streak {
    let activeDays: Set<Date>
    let calendar: Calendar

    init(dates: [Date], calendar: Calendar = .current) {
        self.calendar = calendar
        activeDays = Set(dates.map { calendar.startOfDay(for: $0) })
    }

    /// Days in a row ending today, or yesterday if today has no reviews yet.
    func current(now: Date = .now) -> Int {
        var day = calendar.startOfDay(for: now)
        if !activeDays.contains(day) {
            day = calendar.date(byAdding: .day, value: -1, to: day) ?? day
        }
        var count = 0
        while activeDays.contains(day) {
            count += 1
            day = calendar.date(byAdding: .day, value: -1, to: day) ?? day
        }
        return count
    }

    var longest: Int {
        var best = 0
        for day in activeDays {
            let previous = calendar.date(byAdding: .day, value: -1, to: day) ?? day
            guard !activeDays.contains(previous) else { continue }
            var run = 1
            var next = calendar.date(byAdding: .day, value: 1, to: day) ?? day
            while activeDays.contains(next) {
                run += 1
                next = calendar.date(byAdding: .day, value: 1, to: next) ?? next
            }
            best = max(best, run)
        }
        return best
    }

    func isActive(_ date: Date) -> Bool {
        activeDays.contains(calendar.startOfDay(for: date))
    }
}
