import SwiftUI

/// The small yellow padlock on features the subscription unlocks.
struct LockBadge: View {
    var body: some View {
        Image(systemName: "lock.fill")
            .font(.caption2.weight(.bold))
            .foregroundStyle(Theme.ink)
            .frame(width: 22, height: 22)
            .background(Theme.sunny, in: .circle)
            .accessibilityLabel("Premium")
    }
}
