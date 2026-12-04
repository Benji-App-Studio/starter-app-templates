import SwiftUI

/// The short confirmation pill that drops from the top ("Mood added", "Routine updated").
struct ToastView: View {
    let message: String

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(Theme.success)
            Text(message)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.ink)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.card, in: .capsule)
        .shadow(color: Color.black.opacity(0.12), radius: 12, y: 4)
        .accessibilityElement(children: .combine)
    }
}
