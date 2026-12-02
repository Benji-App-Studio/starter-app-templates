import SwiftUI

/// A label, a figure and its unit, stacked and left-aligned.
struct HistoryFigure: View {
    let label: String
    let value: String
    let unit: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(label)
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.secondary)
            Text(value)
                .font(Theme.Typeface.numeralLarge)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Scale.hero)
            Text(unit)
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.secondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
