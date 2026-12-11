import SwiftUI

/// Art, a line of encouragement and one action, for a tab or list with nothing in it yet.
struct EmptyState: View {
    let art: String
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var breathes = false

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            ArtImage(art, height: Theme.Size.heroArt)
                .offset(y: breathes ? -4 : 0)
            VStack(spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                Text(message)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            if let actionTitle, let action {
                PrimaryButton(title: actionTitle, action: action)
                    .padding(.top, Theme.Spacing.xs)
            }
        }
        .padding(.vertical, Theme.Spacing.xl)
        .frame(maxWidth: .infinity)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: Motion.breath).repeatForever(autoreverses: true)) {
                breathes = true
            }
        }
    }
}
