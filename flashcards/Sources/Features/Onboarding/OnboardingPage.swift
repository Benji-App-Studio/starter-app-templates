import SwiftUI

/// Shared layout for an onboarding step: a visual, a title, a line of body, then the step's content,
/// with the footer pinned at the bottom.
struct OnboardingPage<Visual: View, Content: View, Footer: View>: View {
    let title: String
    var message: String?
    @ViewBuilder var visual: Visual
    @ViewBuilder var content: Content
    @ViewBuilder var footer: Footer

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    visual
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text(title)
                            .font(Theme.Typeface.display)
                            .foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        if let message {
                            Text(message)
                                .font(Theme.Typeface.body)
                                .foregroundStyle(Theme.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    content
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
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
