import SwiftUI

/// Shared layout for an onboarding step that is not a question: the title on top, the visual in the
/// open space below it, then the step's content and a footer pinned at the bottom.
struct OnboardingPage<Visual: View, Content: View, Footer: View>: View {
    let title: String
    var message: String?
    @ViewBuilder var visual: Visual
    @ViewBuilder var content: Content
    @ViewBuilder var footer: Footer

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    VStack(spacing: Theme.Spacing.xs) {
                        Text(title)
                            .font(Theme.Typeface.display)
                            .foregroundStyle(Theme.ink)
                        if let message {
                            Text(message)
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.secondary)
                        }
                    }
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Theme.Spacing.xs)
                    visual
                        .frame(maxWidth: .infinity)
                    content
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.lg)
                .padding(.bottom, Theme.Spacing.md)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
            footer
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
        }
    }
}

extension OnboardingPage where Footer == EmptyView {
    init(title: String, message: String? = nil, @ViewBuilder visual: () -> Visual, @ViewBuilder content: () -> Content) {
        self.init(title: title, message: message, visual: visual, content: content, footer: { EmptyView() })
    }
}
