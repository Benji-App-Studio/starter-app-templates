import SwiftUI

/// Breakfast, Lunch, Dinner, Snacks in one ruled box; the chosen meal is printed in reverse.
struct MealPicker: View {
    @Binding var selection: Meal

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Meal.allCases) { meal in
                let isSelected = meal == selection
                Button {
                    selection = meal
                } label: {
                    Text(meal.label)
                        .font(Theme.Typeface.callout.weight(isSelected ? .heavy : .regular))
                        .foregroundStyle(isSelected ? Theme.onInk : Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                        .background(isSelected ? Theme.ink : .clear)
                }
                .buttonStyle(RowPressStyle())
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .overlay {
            Rectangle().strokeBorder(Theme.ink, lineWidth: Theme.Rule.box)
        }
        .animation(Motion.quick, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
