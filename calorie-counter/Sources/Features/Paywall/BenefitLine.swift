import SwiftUI

/// One benefit as a label line: what you get, and its value in the right column.
struct BenefitLine: View {
    let benefit: Benefit
    let target: Int

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            Text(benefit.text)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            if benefit.showsMacroKeys {
                HStack(spacing: Theme.Spacing.xxs) {
                    ColorKey(color: Theme.protein)
                    ColorKey(color: Theme.carbs)
                    ColorKey(color: Theme.fat)
                }
            } else {
                Text(benefit.value.replacing("{target}", with: target.formatted()))
                    .font(Theme.Typeface.grams.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.trailing)
            }
        }
        .padding(.vertical, Theme.Spacing.xs)
        .overlay(alignment: .bottom) {
            LabelRule(color: Theme.hairline)
        }
        .accessibilityElement(children: .combine)
    }
}
