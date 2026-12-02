import SwiftUI

/// One line of the plan's sum: what it is on the left, the amount in a right-aligned column.
struct BreakdownLine: View {
    let label: String
    let value: String
    var isTotal = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            Text(label)
                .font(isTotal ? Theme.Typeface.headline : Theme.Typeface.body)
                .foregroundStyle(isTotal ? Theme.ink : Theme.secondary)
            Spacer(minLength: Theme.Spacing.xs)
            Text(value)
                .font(isTotal ? Theme.Typeface.numeralRow : Theme.Typeface.body)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
        }
        .padding(.vertical, Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }
}
