import SwiftUI

/// The small "PRO" pill on locked content and on the profile header.
struct ProBadge: View {
    var isLocked = true

    var body: some View {
        Label("PRO", systemImage: isLocked ? "lock.fill" : "crown.fill")
            .font(Theme.Typeface.badge)
            .foregroundStyle(Theme.gold)
            .padding(.horizontal, Theme.Spacing.xs)
            .padding(.vertical, Theme.Spacing.xxs)
            .background(Theme.goldSoft, in: .capsule)
            .accessibilityLabel(isLocked ? "PRO, locked" : "PRO")
    }
}
