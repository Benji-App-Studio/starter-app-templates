import Foundation

/// A day's drinks, summed the way Home shows them.
struct DayIntake: Equatable {
    let totalMl: Int
    let hydrationMl: Int
    let goalMl: Int
    /// Oldest beverage first, so the first drink of the day is the bottom layer.
    let bands: [IntakeBand]

    init(drinks: [Drink], goalMl: Int) {
        let sorted = drinks.sorted { $0.loggedAt < $1.loggedAt }
        totalMl = sorted.reduce(0) { $0 + $1.amountMl }
        hydrationMl = sorted.reduce(0) { $0 + $1.hydrationMl }
        self.goalMl = max(goalMl, 1)
        var order: [String] = []
        var sums: [String: Int] = [:]
        var colors: [String: UInt32] = [:]
        for drink in sorted {
            if sums[drink.beverageID] == nil { order.append(drink.beverageID) }
            sums[drink.beverageID, default: 0] += drink.hydrationMl
            colors[drink.beverageID] = drink.hex
        }
        bands = order.map { IntakeBand(id: $0, colorHex: colors[$0] ?? 0x2F9BF0, hydrationMl: sums[$0] ?? 0) }
    }

    var progress: Double { Double(hydrationMl) / Double(goalMl) }
    var percent: Int { Int((progress * 100).rounded()) }
    var isComplete: Bool { hydrationMl >= goalMl }
    var remainingMl: Int { max(0, goalMl - hydrationMl) }
}
