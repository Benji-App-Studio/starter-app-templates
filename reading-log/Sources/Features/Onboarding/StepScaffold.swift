import SwiftUI

/// The layout every question shares: scrolling content and a fixed action area above the home
/// indicator.
struct StepScaffold<Content: View, Footer: View>: View {
    var spacing: CGFloat = Theme.Spacing.xl
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer

    var body: some View {
        ScrollView {
            VStack(spacing: spacing) { content }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .keyboardDoneBar()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Theme.Spacing.xs) { footer }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.xs)
                .dynamicTypeSize(...Theme.denseTypeLimit)
                .background(Theme.background)
        }
    }
}
