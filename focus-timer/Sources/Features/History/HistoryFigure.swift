import SwiftUI

/// A caption, a number in Unbounded and what it compares to.
struct HistoryFigure: View {
    let caption: String
    let value: String
    let numericValue: Double
    let detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(caption)
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.secondary)
            Text(value)
                .font(Theme.Typeface.numeral)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .contentTransition(.numericText(value: numericValue))
            Text(detail)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
