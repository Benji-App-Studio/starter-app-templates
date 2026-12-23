import SwiftUI

/// The small gold "PRO" capsule on locked tunings, courses and chord sets.
struct ProBadge: View {
    var body: some View {
        Label("PRO", systemImage: "lock.fill")
            .labelStyle(.titleAndIcon)
            .font(Theme.Typeface.badge)
            .foregroundStyle(Theme.onGold)
            .padding(.horizontal, Theme.Spacing.xs)
            .padding(.vertical, Theme.Spacing.xxs)
            .background(Theme.gold, in: .capsule)
            .accessibilityLabel("Pro")
    }
}
