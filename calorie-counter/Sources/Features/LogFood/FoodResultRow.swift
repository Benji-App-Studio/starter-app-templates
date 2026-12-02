import SwiftUI

/// One food in the search results: name and serving, calories in the right column.
struct FoodResultRow: View {
    let food: Food
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(food.name)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                    Text(food.serving)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Text(food.calories, format: .number)
                    .font(Theme.Typeface.headline.weight(.heavy))
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
            }
            .padding(.vertical, Theme.Spacing.sm)
            .overlay(alignment: .bottom) {
                LabelRule(color: Theme.hairline)
            }
        }
        .buttonStyle(RowPressStyle())
        .accessibilityLabel("\(food.name), \(food.serving), \(food.calories) calories")
    }
}
