import SwiftUI

/// One thing the reader said gets in the way, how the app helps, and a small badge.
struct OvercomeRow: View {
    let title: String
    let text: String
    let badge: String
    let symbol: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            Text(text)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
            Label(badge, systemImage: symbol)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.forest)
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.forestSoft, in: .capsule)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
