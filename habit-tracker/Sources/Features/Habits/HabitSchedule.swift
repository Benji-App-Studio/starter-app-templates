import Foundation

/// The weekdays a habit is due, and the weekdays it had before they were changed. Without the old
/// ones, a new plan would rewrite the days that are already over.
nonisolated struct HabitSchedule: Equatable, Sendable {
    /// Weekdays that held until (not with) a day.
    struct Past: Equatable, Sendable {
        let until: Day
        let days: Set<Int>
    }

    /// Weekdays from the last change on. Empty while the habit is archived.
    var days: Set<Int>
    /// Oldest first.
    var past: [Past] = []

    func isDue(_ day: Day) -> Bool {
        (past.first { day < $0.until }?.days ?? days).contains(day.weekday)
    }

    /// Changes the weekdays from `today` on. Several changes on one day keep only the last.
    mutating func change(to new: Set<Int>, today: Day) {
        guard new != days else { return }
        if past.last?.until != today { past.append(Past(until: today, days: days)) }
        days = new
    }

    /// "2027-01-04:135;2027-02-01:0123456", as the habit stores it.
    var text: String {
        past.map { "\($0.until.key):\($0.days.sorted().map(String.init).joined())" }.joined(separator: ";")
    }

    init(days: Set<Int>, text: String = "") {
        self.days = days
        past = text.split(separator: ";").compactMap { part in
            let halves = part.split(separator: ":", omittingEmptySubsequences: false)
            guard halves.count == 2, let until = Day(key: String(halves[0])) else { return nil }
            return Past(until: until, days: Set(halves[1].compactMap(\.wholeNumberValue)))
        }
    }
}
