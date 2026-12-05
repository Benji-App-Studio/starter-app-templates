import Foundation

/// A read-only view over the cached days that answers every question the screens ask:
/// totals for a range, streaks, records, the shape of an average day.
struct ActivityIndex {
    let days: [DayActivity]
    private let byDay: [Date: DayActivity]

    init(days: [DayActivity]) {
        self.days = days.sorted { $0.day < $1.day }
        byDay = Dictionary(days.map { ($0.day, $0) }, uniquingKeysWith: { first, _ in first })
    }

    var isEmpty: Bool { days.allSatisfy { $0.steps == 0 } }

    func activity(on day: Date) -> DayActivity? {
        byDay[DateMath.startOfDay(day)]
    }

    func steps(on day: Date) -> Int {
        activity(on: day)?.steps ?? 0
    }

    func totals(from start: Date, to end: Date) -> ActivityTotals {
        var totals = ActivityTotals()
        for day in days where day.day >= start && day.day < end {
            totals.add(day)
        }
        return totals
    }

    /// Days in a row that reached the goal. Today counts once reached; until then the streak runs to yesterday.
    func streak(goal: Int, today: Date = .now) -> Int {
        var day = DateMath.startOfDay(today)
        if steps(on: day) < goal { day = DateMath.addDays(-1, to: day) }
        var count = 0
        while steps(on: day) >= goal {
            count += 1
            day = DateMath.addDays(-1, to: day)
        }
        return count
    }

    func longestStreak(goal: Int) -> Int {
        var best = 0
        var run = 0
        var previous: Date?
        for day in days {
            let follows = previous.map { DateMath.addDays(1, to: $0) == day.day } ?? false
            if day.steps >= goal {
                run = follows || run == 0 ? run + 1 : 1
                best = max(best, run)
            } else {
                run = 0
            }
            previous = day.day
        }
        return best
    }

    var bestDay: DayActivity? { days.max { $0.steps < $1.steps } }

    /// The best total over periods of `component` (weekOfYear or month), with the period's start.
    func bestPeriod(_ component: Calendar.Component, calendar: Calendar) -> (start: Date, steps: Int)? {
        var totals: [Date: Int] = [:]
        for day in days {
            guard let start = calendar.dateInterval(of: component, for: day.day)?.start else { continue }
            totals[start, default: 0] += day.steps
        }
        return totals.max { $0.value < $1.value }.map { ($0.key, $0.value) }
    }

    var lifetimeSteps: Int { days.reduce(0) { $0 + $1.steps } }

    /// Average steps per hour over the active days in a range.
    func averageDay(from start: Date, to end: Date) -> [Double] {
        let range = days.filter { $0.day >= start && $0.day < end && $0.steps > 0 }
        guard !range.isEmpty else { return Array(repeating: 0, count: 24) }
        return (0..<24).map { hour in
            Double(range.reduce(0) { $0 + ($1.hourly.indices.contains(hour) ? $1.hourly[hour] : 0) }) / Double(range.count)
        }
    }

    /// Steps by part of the day over a range.
    func activeTimes(from start: Date, to end: Date) -> [DayPart: Int] {
        var result: [DayPart: Int] = [:]
        for day in days where day.day >= start && day.day < end {
            for (hour, steps) in day.hourly.enumerated() {
                result[DayPart(hour: hour), default: 0] += steps
            }
        }
        return result
    }

    /// Daily average over the last `count` days before today that have data.
    func recentAverage(days count: Int, today: Date = .now) -> Int {
        let end = DateMath.startOfDay(today)
        let start = DateMath.addDays(-count, to: end)
        let totals = totals(from: start, to: end)
        return totals.activeDays > 0 ? totals.steps / totals.activeDays : 0
    }
}
