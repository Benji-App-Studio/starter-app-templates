import SwiftUI

/// The outlined twin of `PrimaryButton` for a second choice ("Play again", "Restart").
struct SecondaryButton: View {
    let title: String
    var systemImage: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xs) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.xl)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.primaryButton)
            .overlay(Capsule().stroke(Theme.accent.opacity(0.6), lineWidth: Theme.Stroke.selected))
            .contentShape(.capsule)
        }
        .buttonStyle(PrimaryPressStyle())
    }
}
