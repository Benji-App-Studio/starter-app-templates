import Foundation

/// Calories, grams and nutrients summed over some logs.
struct Totals: Equatable {
    var calories = 0
    var protein = 0.0
    var carbs = 0.0
    var fat = 0.0
    var nutrients = Nutrients()
    var entries = 0
    /// Entries whose nutrients are known. When it is lower than `entries`, the sums are a minimum.
    var detailed = 0

    init(_ logs: some Sequence<FoodLog>) {
        for log in logs {
            calories += log.calories
            protein += log.protein
            carbs += log.carbs
            fat += log.fat
            entries += 1
            if let known = log.nutrients {
                nutrients = nutrients + known
                detailed += 1
            }
        }
    }

    /// The average over some days.
    func perDay(_ days: Int) -> Totals {
        var average = self
        let share = 1 / Double(max(days, 1))
        average.calories = Int((Double(calories) * share).rounded())
        average.protein *= share
        average.carbs *= share
        average.fat *= share
        average.nutrients = nutrients * share
        return average
    }
}
