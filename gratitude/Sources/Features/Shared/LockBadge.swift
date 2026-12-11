import SwiftUI

/// The small padlock on a Premium deck, challenge or board while the person is on the free plan.
struct LockBadge: View {
    var body: some View {
        Image(systemName: "lock.fill")
            .font(.caption.weight(.bold))
            .foregroundStyle(Theme.onAccent)
            .frame(width: 26, height: 26)
            .background(Theme.ink.opacity(0.55), in: .circle)
            .accessibilityLabel("Premium")
    }
}
