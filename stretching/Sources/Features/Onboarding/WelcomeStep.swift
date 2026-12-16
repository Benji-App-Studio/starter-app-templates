import SwiftUI

/// Step 1: Noa in her room, edge to edge, then the promise and Start training. The reference's "Log in" link is gone, since Lithe has no accounts.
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
                hero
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
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, typeSize.isAccessibilitySize ? 0 : -Theme.Spacing.section)
            Spacer(minLength: 0)
        }
        .padding(.top, typeSize.isAccessibilitySize ? Theme.Spacing.lg : 0)
    }

    /// Noa in her room, edge to edge, melting into the page under it.
    private var hero: some View {
        Image(decorative: "noa-welcome")
            .resizable()
            .scaledToFill()
            .frame(maxWidth: .infinity)
            .frame(minHeight: 280, maxHeight: 520)
            .clipped()
            .overlay(alignment: .bottom) {
                LinearGradient(colors: [Theme.background.opacity(0), Theme.background],
                               startPoint: .top, endPoint: .bottom)
                    .frame(height: 120)
            }
            .ignoresSafeArea(edges: .top)
            .accessibilityHidden(true)
    }
}
