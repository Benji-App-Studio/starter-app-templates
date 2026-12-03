import Foundation

/// Calories eaten on one day, for the Nutrition chart.
struct DayCalories: Identifiable {
    let day: Int
    let calories: Int

    var id: Int { day }
    var date: Date { DayKey.date(for: day) }
}
