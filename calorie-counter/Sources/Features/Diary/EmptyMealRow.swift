import SwiftUI

/// A meal with nothing in it yet: "Add breakfast" with the meal's suggested share of the day.
/// Tapping it opens the log sheet on that meal.
struct EmptyMealRow: View {
    let meal: Meal
    let budget: Int
    let onAdd: () -> Void

    var body: some View {
        AddRow(
            title: "Add \(meal.label.lowercased())",
            detail: "about \(budget.formatted()) kcal",
            accessibilityValue: "Suggested about \(budget.formatted()) calories",
            action: onAdd
        )
    }
}
