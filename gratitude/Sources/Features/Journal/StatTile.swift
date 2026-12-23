import SwiftUI

/// A big number on a pastel tile (streaks, totals).
struct StatTile: View {
    let value: Int
    let label: String
    let symbol: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Image(systemName: symbol)
                .font(.headline)
                .foregroundStyle(symbol.hasPrefix("flame") ? Theme.flame : Theme.accent)
                .accessibilityHidden(true)
            Text(value, format: .number)
                .font(Theme.Typeface.stat)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText(value: Double(value)))
            Text(label)
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.secondary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.md)
        .background(tint, in: .rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }
}
