import SwiftUI

/// The small lock on Premium items. The item stays tappable and opens the paywall.
struct LockBadge: View {
    var body: some View {
        Image(systemName: "lock.fill")
            .font(.caption2.weight(.bold))
            .foregroundStyle(Theme.onAccent)
            .frame(width: Theme.Size.badge, height: Theme.Size.badge)
            .background(Theme.accent, in: .circle)
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .accessibilityLabel("Premium")
    }
}
