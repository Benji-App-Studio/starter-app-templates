import SwiftUI

/// The raised accent circle in the middle of the tab bar that starts a new record.
struct LogButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "bolt.fill")
                .font(Theme.Typeface.title2)
                .foregroundStyle(Theme.onAccent)
                .frame(width: Theme.Size.logButton, height: Theme.Size.logButton)
                .background(Theme.accent, in: .circle)
                .overlay { Circle().strokeBorder(Theme.background, lineWidth: Theme.Stroke.head * 1.6) }
                .shadow(color: Theme.accent.opacity(0.35), radius: Theme.Spacing.xs, y: Theme.Spacing.xxs)
                .offset(y: -Theme.Spacing.md)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Log an attack")
    }
}
