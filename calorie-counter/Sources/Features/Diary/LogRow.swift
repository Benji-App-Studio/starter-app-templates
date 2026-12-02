import SwiftUI

/// One logged food: name, servings and grams on the left, calories in the right column, a hairline
/// under it. Swipe left to delete (set by the list).
struct LogRow: View {
    let log: FoodLog

    private var servingsText: String {
        let amount = log.servings.formatted(.number.precision(.fractionLength(0...1)))
        return log.servings == 1 ? "1 serving" : "\(amount) servings"
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(log.name)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                AdaptiveStack(rowAlignment: .firstTextBaseline, stackedSpacing: Theme.Spacing.xxs) {
                    Text(servingsText)
                        .font(Theme.Typeface.caption)
                    GramsLine(protein: log.protein, carbs: log.carbs, fat: log.fat)
                }
                .foregroundStyle(Theme.secondary)
                .lineLimit(1)
                MacroSplitBar(protein: log.protein, carbs: log.carbs, fat: log.fat)
                    .padding(.top, Theme.Spacing.xxs)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(log.calories, format: .number)
                .font(Theme.Typeface.headline.weight(.heavy))
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
        }
        .padding(.vertical, Theme.Spacing.sm)
        .overlay(alignment: .bottom) {
            LabelRule(color: Theme.hairline)
        }
        .accessibilityElement(children: .combine)
    }
}
