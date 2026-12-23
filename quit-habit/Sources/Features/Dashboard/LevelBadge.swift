import SwiftUI

/// The small level number on the avatar.
struct LevelBadge: View {
    let level: Int

    var body: some View {
        Text("\(level)")
            .font(Theme.Typeface.small)
            .foregroundStyle(Theme.onSun)
            .monospacedDigit()
            .frame(minWidth: Theme.Size.badge, minHeight: Theme.Size.badge)
            .background(Theme.sun, in: .circle)
            // A badge on the avatar's corner: capped so the digit never spills over the avatar.
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .accessibilityLabel("Level \(level)")
    }
}
