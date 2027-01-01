import Foundation

/// One day's drinks, added up. What counts everywhere in the app is `hydrationMl`: 200 ml of coffee is 120 ml.
struct DayIntake {
    /// Oldest first.
    let drinks: [Drink]
    let totalMl: Int
    let hydrationMl: Int
    let goalMl: Int

    init(drinks: [Drink], goalMl: Int) {
        self.drinks = drinks.sorted { $0.loggedAt < $1.loggedAt }
        totalMl = drinks.reduce(0) { $0 + $1.amountMl }
        hydrationMl = drinks.reduce(0) { $0 + $1.hydrationMl }
        self.goalMl = max(goalMl, 1)
    }

    var share: Double { Double(hydrationMl) / Double(goalMl) }
    /// Rounded down, so 100% is only shown when the goal is really reached.
    var percent: Int { Int(share * 100) }
    var isComplete: Bool { hydrationMl >= goalMl }
    var remainingMl: Int { max(0, goalMl - hydrationMl) }
}
