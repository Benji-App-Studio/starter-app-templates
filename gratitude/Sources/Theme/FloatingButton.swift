import SwiftUI

/// The pill at the bottom right of a tab ("Write Entry", "New section").
struct FloatingButton: View {
    let title: String
    var systemImage = "plus"
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.onAccent)
                .padding(.horizontal, Theme.Spacing.lg)
                .frame(minHeight: Theme.Size.primaryButton - 6)
                .background(Theme.accent, in: .capsule)
                .shadow(color: Theme.accent.opacity(0.35), radius: 12, y: 6)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
