import Foundation

/// Days in a row with the goal met, counting today only once it is met.
enum Streak {
    static func days(drinksByDay: [String: [Drink]], goalByDay: [String: Int], fallbackGoal: Int,
                     today: String = DayKey.key()) -> Int {
        func met(_ day: String) -> Bool {
            let hydration = (drinksByDay[day] ?? []).reduce(0) { $0 + $1.hydrationMl }
            return hydration >= (goalByDay[day] ?? fallbackGoal)
        }
        var day = met(today) ? today : DayKey.adding(-1, to: today)
        var count = 0
        while met(day), count < 3650 {
            count += 1
            day = DayKey.adding(-1, to: day)
        }
        return count
    }
}
