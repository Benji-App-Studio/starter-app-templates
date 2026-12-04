import SwiftUI

/// "Tap your avatar to make it yours", shown once after onboarding.
struct AvatarTipBubble: View {
    let onClose: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text("Tap your avatar to make it yours and see your level.")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.onAccent)
                .frame(maxWidth: .infinity, alignment: .leading)
            IconButton(title: "Dismiss tip", systemImage: "xmark", tint: Theme.onAccent, action: onClose)
        }
        .padding(.leading, Theme.Spacing.md)
        .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.bubble))
    }
}
