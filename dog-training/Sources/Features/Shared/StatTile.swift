import SwiftUI

/// A value over a small label, on a white tile.
struct StatTile: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(value)
                .font(Theme.Typeface.headline.monospacedDigit())
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .contentTransition(.numericText())
            Text(label)
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.muted)
        }
        .padding(Theme.Spacing.sm)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.thumb)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        .accessibilityElement(children: .combine)
    }
}
