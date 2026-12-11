import SwiftUI

/// A number with a label under it, used on the completion screen and in Progress.
struct StatTile: View {
    let value: String
    let label: String
    var symbol: String?
    var tint: Color = Theme.accent

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            if let symbol {
                Image(systemName: symbol)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(tint)
                    .accessibilityHidden(true)
            }
            Text(value)
                .font(Theme.Typeface.stat.monospacedDigit())
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(padding: Theme.Spacing.md)
        .accessibilityElement(children: .combine)
    }
}
