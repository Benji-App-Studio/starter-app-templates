import Foundation

/// History's numbers, worked out once from the drinks and the recorded goals.
struct HydrationStats {
    /// Days with at least one drink, newest first.
    let days: [DaySummary]
    /// The last seven days, oldest first, including days with nothing logged.
    let week: [DaySummary]
    let today: String

    init(drinks: [Drink], goals: [DayGoal], currentGoalMl: Int, today: String = DayKey.key()) {
        self.today = today
        var totals: [String: Int] = [:]
        for drink in drinks {
            totals[drink.day, default: 0] += drink.amountMl
        }
        let goalByDay = Dictionary(goals.map { ($0.day, $0.goalMl) }, uniquingKeysWith: { _, last in last })
        days = totals.keys.sorted(by: >).map { day in
            DaySummary(day: day, totalMl: totals[day] ?? 0, goalMl: goalByDay[day] ?? currentGoalMl)
        }
        week = DayKey.recent(7, endingOn: today).map { day in
            DaySummary(day: day, totalMl: totals[day] ?? 0, goalMl: goalByDay[day] ?? currentGoalMl)
        }
    }

    var isEmpty: Bool { days.isEmpty }

    var weekReachedCount: Int { week.count(where: \.reached) }

    var reachedCount: Int { days.count(where: \.reached) }

    /// Consecutive days the goal was reached, counting back from today. Today only counts once it
    /// is reached, so an unfinished day never breaks the streak.
    var streak: Int {
        let reached = Set(days.filter(\.reached).map(\.day))
        var day = reached.contains(today) ? today : DayKey.adding(-1, to: today)
        var count = 0
        while reached.contains(day) {
            count += 1
            day = DayKey.adding(-1, to: day)
        }
        return count
    }

    /// Average total over the days with at least one drink, or 0.
    var averageMl: Int {
        guard !days.isEmpty else { return 0 }
        let total = days.reduce(0) { $0 + $1.totalMl }
        return Int((Double(total) / Double(days.count)).rounded())
    }

    /// Top of the week chart: the goal plus 15 %, or the biggest day if it went past that.
    var chartTopMl: Int {
        let goal = week.last?.goalMl ?? 0
        return max(Int(Double(goal) * 1.15), week.map(\.totalMl).max() ?? 0, 1)
    }
}
