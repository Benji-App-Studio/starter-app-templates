import Foundation

/// Time free, money kept and units not had over a stretch of time at fixed daily rates.
nonisolated struct Savings: Equatable {
    var elapsed: TimeInterval
    var money: Double
    var units: Double

    static let zero = Savings(elapsed: 0, money: 0, units: 0)
    /// The stretch the onboarding plan projects: the first month.
    static let firstMonthDays = 30
    /// The stretch Settings and the not-started Counter put a year's figure on.
    static let yearDays = 365

    init(elapsed: TimeInterval, money: Double, units: Double) {
        self.elapsed = elapsed
        self.money = money
        self.units = units
    }

    /// An attempt's savings at `now`, or at `endedAt` once it has ended.
    init(startedAt: Date, endedAt: Date?, unitsPerDay: Double, costPerDay: Double, now: Date) {
        let end = endedAt ?? now
        let elapsed = max(0, end.timeIntervalSince(startedAt))
        let days = elapsed / DurationParts.day
        self.init(elapsed: elapsed, money: days * costPerDay, units: days * unitsPerDay)
    }

    /// Projected savings over `days` at the given rates: the onboarding plan and the paywall.
    static func projected(unitsPerDay: Double, costPerDay: Double, days: Double) -> Savings {
        Savings(elapsed: days * DurationParts.day, money: costPerDay * days, units: unitsPerDay * days)
    }

    static func + (lhs: Savings, rhs: Savings) -> Savings {
        Savings(elapsed: lhs.elapsed + rhs.elapsed, money: lhs.money + rhs.money, units: lhs.units + rhs.units)
    }
}
