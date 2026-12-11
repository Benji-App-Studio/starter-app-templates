import SwiftUI

/// One number on Progress: streak, breaths or minutes.
struct StatTile: View {
    let title: String
    let value: Int
    let symbol: String

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Image(systemName: symbol)
                .foregroundStyle(Theme.accent)
                .accessibilityHidden(true)
            Text("\(value)")
                .font(Theme.Typeface.display.monospacedDigit())
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText(value: Double(value)))
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(title)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        .accessibilityElement(children: .combine)
    }
}
