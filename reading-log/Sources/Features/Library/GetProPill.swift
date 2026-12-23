import SwiftUI

/// The small "Get Pro" button with a sparkle, shown to free readers.
struct GetProPill: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label("Get Pro", systemImage: "sparkles")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.onGold)
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, Theme.Spacing.sm)
                .frame(minHeight: Theme.Size.tapTarget - Theme.Spacing.xs)
                .background(Theme.gold, in: .capsule)
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
