import SwiftUI

/// A number and what it counts.
struct HistoryStat: View {
    let value: String
    let label: String
    var highlighted = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(value)
                .font(Theme.Typeface.stat)
                .monospacedDigit()
                .foregroundStyle(highlighted ? Theme.gold : Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
