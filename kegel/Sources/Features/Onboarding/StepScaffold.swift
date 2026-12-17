import SwiftUI

/// The layout every onboarding step shares: scrolling content with the gutter, and an optional
/// pinned primary button (with an optional quiet second choice) that never covers the content.
struct StepScaffold<Content: View>: View {
    var buttonTitle: String?
    var isEnabled = true
    var onButton: () -> Void = {}
    var secondaryTitle: String?
    var onSecondary: () -> Void = {}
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
                BottomBar {
                    PrimaryButton(title: buttonTitle, isEnabled: isEnabled, action: onButton)
                    if let secondaryTitle {
                        SecondaryButton(title: secondaryTitle, action: onSecondary)
                    }
                }
            }
        }
    }
}
