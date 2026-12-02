import Foundation

/// What the counter needs to turn time into money and units. Editable in Settings; copied onto each
/// attempt when it starts.
nonisolated struct QuitProfile: Codable, Equatable {
    var habit: HabitID
    var unitsPerDay: Int
    var costPerDay: Double
    var currency: QuitCurrency

    /// First-launch values, computed from the onboarding answers.
    init(answers: [String: String]) {
        let habit = answers["habit"].flatMap(HabitID.init(rawValue:)) ?? .smoking
        let amount = answers["amount"].flatMap(AmountID.init(rawValue:)) ?? .moderate
        let spend = answers["spend"].flatMap(SpendID.init(rawValue:)) ?? .fiveTo10
        self.habit = habit
        unitsPerDay = habit.habit.unitsPerDay[amount] ?? 1
        costPerDay = spend.costPerDay
        currency = .usd
    }

    /// The step the Settings stepper uses at the current value.
    var unitsStep: Int { unitsPerDay >= 50 ? 10 : 1 }
    var costStep: Double { costPerDay >= 20 ? 1 : 0.5 }

    static let unitsRange = 1...1_000
    static let costRange = 0.0...500.0

    /// One stepper press, clamped and rounded to cents like the original stepper.
    mutating func stepUnits(by direction: Int) {
        unitsPerDay = min(Self.unitsRange.upperBound, max(Self.unitsRange.lowerBound, unitsPerDay + direction * unitsStep))
    }

    mutating func stepCost(by direction: Double) {
        let next = ((costPerDay + direction * costStep) * 100).rounded() / 100
        costPerDay = min(Self.costRange.upperBound, max(Self.costRange.lowerBound, next))
    }
}
