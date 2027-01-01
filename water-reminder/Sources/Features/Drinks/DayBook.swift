import Foundation

/// Every day at once: the drinks, the goal that applied, and what follows from them. Pages get one book and do not
/// add up by themselves, so the same day shows the same number everywhere.
struct DayBook {
    let days: [String: DayIntake]
    let goals: [String: Int]
    /// Today's goal, and the goal of a past day that has none of its own.
    let goalMl: Int

    init(drinks: [Drink], goals: [DayGoal], goalMl: Int) {
        let byDay = Dictionary(goals.map { ($0.day, $0.goalMl) }, uniquingKeysWith: { $1 })
        self.goalMl = goalMl
        self.goals = byDay
        days = Dictionary(grouping: drinks, by: \.day).reduce(into: [:]) { result, entry in
            result[entry.key] = DayIntake(drinks: entry.value, goalMl: byDay[entry.key] ?? goalMl)
        }
    }

    func day(_ key: String, today: String) -> DayIntake {
        if key == today { return DayIntake(drinks: days[key]?.drinks ?? [], goalMl: goalMl) }
        return days[key] ?? DayIntake(drinks: [], goalMl: goals[key] ?? goalMl)
    }

    func isMet(_ key: String, today: String) -> Bool { day(key, today: today).isComplete }

    /// Days in a row with the goal reached. Today counts once it is reached, and does not break the row before that.
    func streak(today: String) -> Int {
        var key = isMet(today, today: today) ? today : DayKey.adding(-1, to: today)
        var count = 0
        while days[key] != nil, isMet(key, today: today) {
            count += 1
            key = DayKey.adding(-1, to: key)
        }
        return count
    }

    var firstDay: String? { days.keys.min() }
    var lastDrink: Date? { days.keys.max().flatMap { days[$0]?.drinks.last?.loggedAt } }
}
