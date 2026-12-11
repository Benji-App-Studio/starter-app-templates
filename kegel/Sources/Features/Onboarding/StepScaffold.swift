import SwiftUI

/// The layout every onboarding step shares: scrolling content with the gutter, and an optional
/// pinned primary button that never covers the content.
struct StepScaffold<Content: View>: View {
    var buttonTitle: String?
    var isEnabled = true
    var onButton: () -> Void = {}
    @ViewBuilder let content: () -> Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                content()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            if let buttonTitle {
                PrimaryButton(title: buttonTitle, isEnabled: isEnabled, action: onButton)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.sm)
                    .padding(.bottom, Theme.Spacing.xs)
                    .background(Theme.background)
                    .dynamicTypeSize(...Theme.denseTypeLimit)
            }
        }
    }
}
