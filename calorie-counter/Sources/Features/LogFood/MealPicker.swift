import SwiftUI

/// Breakfast, Lunch, Dinner, Snacks in one ruled box; the chosen meal is printed in reverse.
/// At accessibility text sizes the four meals sit two by two so no name is cut off.
struct MealPicker: View {
    @Binding var selection: Meal

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var rows: [[Meal]] {
        let meals = Meal.allCases
        guard dynamicTypeSize.isAccessibilitySize else { return [meals] }
        return stride(from: 0, to: meals.count, by: 2).map { Array(meals[$0..<min($0 + 2, meals.count)]) }
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(rows, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(row) { meal in
                        MealPickerCell(meal: meal, isSelected: meal == selection) {
                            selection = meal
                        }
                    }
                }
            }
        }
        .overlay {
            Rectangle().strokeBorder(Theme.ink, lineWidth: Theme.Rule.box)
        }
        .animation(Motion.quick, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
