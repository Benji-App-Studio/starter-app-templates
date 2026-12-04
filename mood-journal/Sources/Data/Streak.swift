import Foundation

/// The streak counts days in a row with anything done: a mood card, a guided journal, a routine
/// task or a finished test. Today not done yet does not break it until the day is over.
struct Streak {
    let current: Int
    let best: Int
    let activeDays: Set<Date>

    init(days: [Date], today: Date = .now) {
        let set = Set(days.map(DayMath.start))
        activeDays = set
        var count = 0
        var cursor = DayMath.start(today)
        if !set.contains(cursor) { cursor = DayMath.add(days: -1, to: cursor) }
        while set.contains(cursor) {
            count += 1
            cursor = DayMath.add(days: -1, to: cursor)
        }
        current = count
        var best = 0
        var run = 0
        var previous: Date?
        for day in set.sorted() {
            if let previous, DayMath.add(days: 1, to: previous) == day { run += 1 } else { run = 1 }
            best = max(best, run)
            previous = day
        }
        self.best = best
    }

    func isActive(_ day: Date) -> Bool { activeDays.contains(DayMath.start(day)) }
}
