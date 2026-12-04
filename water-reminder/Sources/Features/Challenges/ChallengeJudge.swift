import Foundation

/// Checks a challenge day by day against the logged drinks.
enum ChallengeJudge {
    /// `drinksByDay` and `goalByDay` are keyed by `DayKey`; `fallbackGoal` covers days with no recorded goal.
    static func state(challenge: Challenge, start: String, today: String = DayKey.key(),
                      drinksByDay: [String: [Drink]], goalByDay: [String: Int], fallbackGoal: Int) -> ChallengeState {
        let total = ChallengeCatalog.days
        var day = start
        var index = 1
        while day < today, index <= total {
            if !isKept(day, challenge: challenge, drinksByDay: drinksByDay, goalByDay: goalByDay, fallbackGoal: fallbackGoal) {
                return .missed(day: day)
            }
            if index == total { return .finished }
            day = DayKey.adding(1, to: day)
            index += 1
        }
        let todayDone = isKept(today, challenge: challenge, drinksByDay: drinksByDay, goalByDay: goalByDay, fallbackGoal: fallbackGoal)
        if index >= total, todayDone { return .finished }
        return .running(day: index, todayDone: todayDone)
    }

    static func isKept(_ day: String, challenge: Challenge, drinksByDay: [String: [Drink]],
                       goalByDay: [String: Int], fallbackGoal: Int) -> Bool {
        let drinks = drinksByDay[day] ?? []
        let goal = goalByDay[day] ?? fallbackGoal
        let hydration = drinks.reduce(0) { $0 + $1.hydrationMl }
        return hydration >= goal && challenge.rule.isKept(by: drinks)
    }
}
