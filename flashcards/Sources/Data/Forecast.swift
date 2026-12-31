import Foundation

/// How many reviews wait on each of the coming days. Overdue cards wait today. A day's cards that are
/// left undone are still there the day after, so the reminder count adds them up.
struct Forecast {
    /// Reviews that come due on each day, today first.
    let due: [Int]
    /// New cards that have no day yet.
    let new: Int

    init(cards: [Card], days: Int, now: Date = .now, calendar: Calendar = .current) {
        var due = Array(repeating: 0, count: days)
        var new = 0
        let today = calendar.startOfDay(for: now)
        for card in cards {
            guard let date = card.due else {
                new += 1
                continue
            }
            let offset = max(0, calendar.dateComponents([.day], from: today, to: calendar.startOfDay(for: date)).day ?? 0)
            if offset < days { due[offset] += 1 }
        }
        self.due = due
        self.new = new
    }

    /// What waits on each day if nothing is studied before it.
    var waiting: [Int] {
        var total = 0
        return due.map { count in
            total += count
            return total
        }
    }
}
