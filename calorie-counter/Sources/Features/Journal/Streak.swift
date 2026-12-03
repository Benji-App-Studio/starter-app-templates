import Foundation

/// Days in a row with at least one food logged, counting back from today (or yesterday, so an
/// unlogged morning does not break the run).
enum Streak {
    static func count(days: Set<Int>, today: Int = DayKey.today) -> Int {
        var day = days.contains(today) ? today : DayKey.shift(today, by: -1)
        var count = 0
        while days.contains(day) {
            count += 1
            day = DayKey.shift(day, by: -1)
        }
        return count
    }

    /// The seed's growth stage, 1 to 5, from the streak.
    static func plantStage(streak: Int) -> Int {
        switch streak {
        case 0: 1
        case 1...2: 2
        case 3...6: 3
        case 7...13: 4
        default: 5
        }
    }
}
