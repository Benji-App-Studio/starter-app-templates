import SwiftUI

/// "Level 2" on the path where a new level begins.
struct LevelMarker: View {
    let level: Int

    var body: some View {
        Text("Level \(level)")
            .font(Theme.Typeface.badge)
            .foregroundStyle(Theme.onCaramel)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.tapTarget * 0.7)
            .background(Theme.caramel, in: .capsule)
            .padding(.bottom, Theme.Spacing.md)
            .accessibilityAddTraits(.isHeader)
    }
}
