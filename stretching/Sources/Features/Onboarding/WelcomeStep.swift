import SwiftUI

/// Step 1: Noa waves hello. The reference's "Log in" link is gone, since Lithe has no accounts.
struct WelcomeStep: View {
    let onStart: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                // Large text can be taller than the screen: let it scroll above the pinned button.
                ScrollView { content }
                    .scrollBounceBehavior(.basedOnSize)
            } else {
                content
            }
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Start training", action: onStart)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xs)
                .background(Theme.background)
        }
    }

    private var content: some View {
        VStack(spacing: Theme.Spacing.lg) {
            if !typeSize.isAccessibilitySize {
                PoseArt(art: "noa-wave", radius: Theme.Radius.card * 2, padding: Theme.Spacing.lg)
                    .frame(maxHeight: 380)
            }
            VStack(spacing: Theme.Spacing.xs) {
                Text("Stretch a little,\nfeel a lot better")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                Text("Guided stretching classes and programs, built around your body and your day.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.lg)
    }
}
