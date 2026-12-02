import Foundation

/// What a marker is worth at the run's rates: the money kept and units not had by the time it is
/// reached. "$4 kept, 5 cigarettes not smoked"; only the units when the habit cost nothing.
nonisolated enum MilestoneWorth {
    static func text(for milestone: Milestone, unitsPerDay: Double, costPerDay: Double, habit: Habit, currency: QuitCurrency) -> String {
        let worth = Savings.projected(unitsPerDay: unitsPerDay, costPerDay: costPerDay, days: milestone.after / DurationParts.day)
        let units = "\(habit.units(worth.units)) \(habit.avoidedLabel)"
        guard costPerDay > 0 else { return units }
        return "\(currency.format(worth.money, fractionDigits: 0)) kept, \(units)"
    }
}
