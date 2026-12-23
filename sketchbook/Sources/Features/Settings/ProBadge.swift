import SwiftUI

/// A small "PRO" tag next to features that need a subscription.
struct ProBadge: View {
    var body: some View {
        Text("PRO")
            .font(Theme.Typeface.small.weight(.bold))
            .foregroundStyle(Theme.onAccent)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Theme.accent, in: .capsule)
            .accessibilityLabel("Pro")
    }
}
