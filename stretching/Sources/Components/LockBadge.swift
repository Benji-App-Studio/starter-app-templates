import SwiftUI

/// A small lock on a Pro class or program, so the free ones are clear at a glance.
struct LockBadge: View {
    let isLocked: Bool
    var compact = false

    var body: some View {
        if isLocked {
            Image(systemName: "lock.fill")
                .font(.system(size: compact ? 10 : 12, weight: .bold))
                .foregroundStyle(Theme.onAccent)
                .padding(compact ? 5 : 7)
                .background(Theme.ink.opacity(0.75), in: .circle)
                .padding(compact ? 3 : Theme.Spacing.xs)
                .accessibilityLabel("Needs \(AppConfig.name) Pro")
        }
    }
}
