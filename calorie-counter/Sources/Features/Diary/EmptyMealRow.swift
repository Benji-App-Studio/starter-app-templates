import SwiftUI

/// A meal with nothing in it yet. Tapping it opens the log sheet on that meal.
struct EmptyMealRow: View {
    let meal: Meal
    let onAdd: () -> Void

    var body: some View {
        Button(action: onAdd) {
            Text("Nothing logged yet")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget, alignment: .leading)
                .padding(.vertical, Theme.Spacing.xxs)
                .overlay(alignment: .bottom) {
                    LabelRule(color: Theme.hairline)
                }
        }
        .buttonStyle(RowPressStyle())
        .accessibilityLabel("Nothing logged for \(meal.label.lowercased()) yet")
        .accessibilityHint("Adds food to \(meal.label.lowercased())")
    }
}
