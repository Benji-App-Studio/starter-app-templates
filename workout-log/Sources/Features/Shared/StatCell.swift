import SwiftUI

/// One cell of a scoreboard row: a label over a condensed number and its unit.
struct StatCell: View {
    let label: String
    let value: String
    var unit: String?
    var tint: Color = Theme.ink

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(label)
                .font(Theme.Typeface.column)
                .foregroundStyle(Theme.muted)
                .lineLimit(1)
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xxs) {
                Text(value)
                    .font(Theme.Typeface.numeralSmall)
                    .foregroundStyle(tint)
                    .contentTransition(.numericText())
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Fit.number)
                if let unit {
                    Text(unit)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }
}
