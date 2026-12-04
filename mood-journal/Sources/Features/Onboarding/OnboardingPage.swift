import SwiftUI

/// The shared page shape: scrolling content above one pinned main button.
struct OnboardingPage<Content: View>: View {
    let button: String
    var isEnabled = true
    let action: () -> Void
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    content
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.lg)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
            PrimaryButton(title: button, isEnabled: isEnabled, action: action)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
        }
    }
}
