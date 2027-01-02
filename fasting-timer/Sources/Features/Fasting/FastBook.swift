import Foundation

/// The only place for days, days in a row, the longest fast and the average. A fast counts on the day it ended, and it
/// reached its goal when it was as long as its own candle.
struct FastBook {
    let active: Fast?
    /// Newest first.
    let finished: [Fast]
    /// Finished fasts by the day they ended (`FastCalendar.dayNumber`).
    let byDay: [Int: [Fast]]
    let streak: Int
    let longestStreak: Int

    init(_ fasts: [Fast], today: Int) {
        active = fasts.filter(\.isRunning).max { $0.startedAt < $1.startedAt }
        finished = fasts.filter { !$0.isRunning }.sorted { ($0.endedAt ?? .distantPast) > ($1.endedAt ?? .distantPast) }
        byDay = Dictionary(grouping: finished) { FastCalendar.dayNumber($0.endedAt ?? .distantPast) }
        let reached = byDay.filter { $0.value.contains { $0.isGoalReached(at: .distantFuture) } }.keys.sorted()
        var longest = 0, run = 0
        var previous: Int?
        for day in reached {
            run = previous == day - 1 ? run + 1 : 1
            longest = max(longest, run)
            previous = day
        }
        longestStreak = longest
        // Today can still come: the row ends today or yesterday.
        streak = previous.map { $0 >= today - 1 } == true ? run : 0
    }

    var longest: Fast? { finished.max { $0.duration(at: .now) < $1.duration(at: .now) } }

    /// The average of the last 30 days, in seconds. Nil without a fast.
    func average(today: Int) -> TimeInterval? {
        let recent = byDay.filter { $0.key > today - 30 }.flatMap(\.value)
        guard !recent.isEmpty else { return nil }
        return recent.reduce(0) { $0 + $1.duration(at: .now) } / Double(recent.count)
    }

    func day(_ number: Int) -> FastDay {
        FastDay(number: number, fasts: byDay[number] ?? [])
    }

    var firstDay: Int? { byDay.keys.min() }
}

/// One day on the shelf.
struct FastDay: Identifiable {
    /// `FastCalendar.dayNumber`.
    let number: Int
    let fasts: [Fast]

    var id: Int { number }
    var date: Date { FastCalendar.date(ofDay: number) }
    var length: TimeInterval { fasts.reduce(0) { $0 + $1.duration(at: .now) } }
    var isReached: Bool { fasts.contains { $0.isGoalReached(at: .distantFuture) } }
}
