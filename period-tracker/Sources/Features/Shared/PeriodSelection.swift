import Foundation

/// How a tap on a day changes the set of period days. A tap on a marked day clears it. A tap next to
/// a marked day extends that period by one day. A tap anywhere else starts a new period there and
/// fills the usual length, stopping at today.
enum PeriodSelection {
    static func tap(_ day: Date, in days: Set<Date>, periodLength: Int, today: Date = .now) -> Set<Date> {
        let key = DayKey.of(day)
        var result = days
        if result.contains(key) {
            result.remove(key)
            return result
        }
        let touchesPeriod = result.contains(DayKey.add(-1, to: key)) || result.contains(DayKey.add(1, to: key))
        if touchesPeriod {
            result.insert(key)
            return result
        }
        let limit = DayKey.of(today)
        for offset in 0..<max(periodLength, 1) {
            let next = DayKey.add(offset, to: key)
            if next > limit || (offset > 0 && result.contains(DayKey.add(1, to: next))) { break }
            result.insert(next)
        }
        return result
    }
}
