import SwiftUI

/// One meal in the picker: ink on paper, or paper on ink when chosen.
struct MealPickerCell: View {
    let meal: Meal
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(meal.label)
                .font(Theme.Typeface.callout.weight(isSelected ? .heavy : .regular))
                .foregroundStyle(isSelected ? Theme.onInk : Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, Theme.Spacing.xxs)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                .background(isSelected ? Theme.ink : .clear)
        }
        .buttonStyle(RowPressStyle())
        .accessibilityLabel(meal.label)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
