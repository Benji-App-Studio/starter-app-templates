import SwiftUI

/// A meal with nothing in it yet: an outlined plus, "Add breakfast", and the meal's suggested share
/// of the day on the right. Tapping it opens the log sheet on that meal.
struct EmptyMealRow: View {
    let meal: Meal
    let budget: Int
    let onAdd: () -> Void

    var body: some View {
        Button(action: onAdd) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "plus")
                    .font(Theme.Typeface.caption.weight(.heavy))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.addSquare, height: Theme.Size.addSquare)
                    .overlay {
                        Rectangle()
                            .strokeBorder(Theme.ink, style: StrokeStyle(lineWidth: Theme.Rule.hair, dash: [3, 3]))
                    }
                Text("Add \(meal.label.lowercased())")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Spacer(minLength: Theme.Spacing.sm)
                Text("about \(budget.formatted()) kcal")
                    .font(Theme.Typeface.gramsSmall)
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget, alignment: .leading)
            .padding(.vertical, Theme.Spacing.xs)
            .contentShape(.rect)
            .overlay(alignment: .bottom) {
                LabelRule(color: Theme.hairline)
            }
        }
        .buttonStyle(RowPressStyle())
        .accessibilityLabel("Add \(meal.label.lowercased())")
        .accessibilityValue("Suggested about \(budget.formatted()) calories")
    }
}
