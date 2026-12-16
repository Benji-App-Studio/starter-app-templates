import SwiftUI

/// The short dark confirmation that drops over the header ("Mood added", "Routine updated").
struct ToastView: View {
    let message: String

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(systemName: "checkmark.circle.fill")
                .font(.title3)
                .symbolRenderingMode(.palette)
                .foregroundStyle(Theme.toastInk, Theme.accent)
            Text(message)
                .font(Theme.Typeface.body.weight(.medium))
                .foregroundStyle(Theme.toastInk)
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .frame(minHeight: Theme.Size.toast)
        .background(Theme.toast, in: .rect(cornerRadius: Theme.Radius.small + 2))
        .background(.ultraThinMaterial, in: .rect(cornerRadius: Theme.Radius.small + 2))
        .shadow(color: Color.black.opacity(0.16), radius: 12, y: 4)
        .accessibilityElement(children: .combine)
    }
}
