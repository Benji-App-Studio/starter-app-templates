import Foundation

/// Everything worked out from the reading sessions: totals, per-day sums, streaks and records.
/// Built once per screen from the sessions query.
struct ReadingStats {
    let sessions: [ReadingSession]
    private(set) var secondsByDay: [Int: Int] = [:]
    private(set) var pagesByDay: [Int: Int] = [:]
    /// Days a streak freeze was used on; they keep a streak alive without reading.
    let frozenDays: Set<Int>

    init(sessions: [ReadingSession], frozenDays: Set<Int> = []) {
        self.sessions = sessions
        self.frozenDays = frozenDays
        for session in sessions {
            let day = DayKey.number(for: session.date)
            secondsByDay[day, default: 0] += session.seconds
            pagesByDay[day, default: 0] += session.pages
        }
    }

    var totalSeconds: Int { sessions.reduce(0) { $0 + $1.seconds } }
    var totalPages: Int { sessions.reduce(0) { $0 + $1.pages } }
    var readingDays: Int { secondsByDay.count }
    var mostPagesInDay: Int { pagesByDay.values.max() ?? 0 }
    var mostMinutesInDay: Int { (secondsByDay.values.max() ?? 0) / 60 }

    var pagesPerHour: Double? {
        let timed = sessions.filter { $0.seconds >= 60 && $0.pages > 0 }
        let seconds = timed.reduce(0) { $0 + $1.seconds }
        guard seconds > 0 else { return nil }
        return Double(timed.reduce(0) { $0 + $1.pages }) / (Double(seconds) / 3600)
    }

    var daysSinceLastSession: Int? {
        guard let last = secondsByDay.keys.max() else { return nil }
        return max(DayKey.today - last, 0)
    }

    func seconds(on day: Int) -> Int { secondsByDay[day] ?? 0 }
    func pages(on day: Int) -> Int { pagesByDay[day] ?? 0 }

    func counts(_ day: Int) -> Bool {
        secondsByDay[day] != nil || frozenDays.contains(day)
    }

    /// Consecutive reading days ending today, or yesterday when today has no session yet.
    var currentStreak: Int {
        let today = DayKey.today
        var day = counts(today) ? today : today - 1
        var length = 0
        while counts(day) {
            length += 1
            day -= 1
        }
        return length
    }

    var longestStreak: Int {
        let days = Set(secondsByDay.keys).union(frozenDays).sorted()
        var best = 0
        var run = 0
        var previous: Int?
        for day in days {
            run = previous == day - 1 ? run + 1 : 1
            best = max(best, run)
            previous = day
        }
        return best
    }

    /// True when yesterday was missed and the day before was a reading day: a repair can mend it.
    var canRepairStreak: Bool {
        let today = DayKey.today
        return !counts(today - 1) && counts(today - 2)
    }

    func sessions(in interval: DateInterval) -> [ReadingSession] {
        sessions.filter { interval.contains($0.date) }
    }

    func seconds(in interval: DateInterval) -> Int {
        sessions(in: interval).reduce(0) { $0 + $1.seconds }
    }

    func pages(in interval: DateInterval) -> Int {
        sessions(in: interval).reduce(0) { $0 + $1.pages }
    }

    /// The reader's level: one for every full hour read, starting at 1.
    var level: Int { totalSeconds / 3600 + 1 }

    var minutesToNextLevel: Int { 60 - totalSeconds % 3600 / 60 }

    var levelProgress: Double { Double(totalSeconds % 3600) / 3600 }
}
