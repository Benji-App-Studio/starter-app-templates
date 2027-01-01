import Foundation

/// The last seven full days in a few true sentences. Nothing here is a guess: it is counted from the log.
struct WeekReview {
    let loggedDays: Int
    /// Of the logged days only, so an empty day is not a day without food.
    let average: Int
    /// Logged days within a tenth of the goal.
    let steadyDays: Int
    /// The foods logged most often.
    let favorites: [(name: String, times: Int)]
    /// The meal with the most calories, and its share.
    let biggestMeal: (meal: Meal, share: Int)?
    let tip: String

    init(logs: [FoodLog], goal: Int, macros: Macros) {
        let days = Dictionary(grouping: logs, by: \.day)
        let sums = days.values.map { $0.reduce(0) { $0 + $1.calories } }
        loggedDays = days.count
        average = sums.isEmpty ? 0 : sums.reduce(0, +) / sums.count
        steadyDays = sums.count { abs(Double($0 - goal)) <= Double(goal) * 0.1 }
        favorites = Dictionary(grouping: logs, by: \.name).map { ($0.key, $0.value.count) }
            .sorted { ($0.1, $1.0) > ($1.1, $0.0) }.prefix(3).map { (name: $0.0, times: $0.1) }
        let all = sums.reduce(0, +)
        biggestMeal = Dictionary(grouping: logs, by: \.meal).mapValues { $0.reduce(0) { $0 + $1.calories } }
            .max { $0.value < $1.value }.map { ($0.key, all > 0 ? $0.value * 100 / all : 0) }
        let totals = Totals(logs)
        let count = Double(max(days.count, 1))
        tip = if days.count < 4 {
            "Log on a few more days. From four on, the week says something about you."
        } else if totals.protein / count < macros.protein * 0.8 {
            "You were low on protein, with about \(Int(totals.protein / count)) g a day. An egg or a pot of yogurt at breakfast closes much of it."
        } else if totals.detailed * 2 > totals.entries, totals.nutrients.fiber / count < macros.fiber * 0.7 {
            "Fibre was low. Beans, fruit with its skin or whole grain bread, once a day, makes the difference."
        } else if average > goal + goal / 10 {
            "You were above your goal by about \(average - goal) calories a day. Look at the biggest meal first."
        } else if average < goal - goal / 5 {
            "You ate much less than your goal. If you are often tired or hungry, eat more. It works better."
        } else {
            "A steady week. Change nothing."
        }
    }
}
