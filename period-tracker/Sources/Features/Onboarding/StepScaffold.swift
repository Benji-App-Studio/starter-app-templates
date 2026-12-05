import SwiftUI

/// A step's scrolling content with its buttons pinned at the bottom: a primary pill, and an
/// optional secondary pill beside it ("Not sure"), as in the reference.
struct StepScaffold<Content: View>: View {
    var primaryTitle: String?
    var primaryEnabled = true
    var secondaryTitle: String?
    var onPrimary: () -> Void = {}
    var onSecondary: () -> Void = {}
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            content
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.xl)
                .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            if primaryTitle != nil || secondaryTitle != nil {
                HStack(spacing: Theme.Spacing.sm) {
                    if let secondaryTitle {
                        PrimaryButton(title: secondaryTitle, fill: Theme.violetSoft, ink: Theme.violet, action: onSecondary)
                    }
                    if let primaryTitle {
                        PrimaryButton(title: primaryTitle, isEnabled: primaryEnabled, action: onPrimary)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.md)
                .background(Theme.background)
            }
        }
    }
}
