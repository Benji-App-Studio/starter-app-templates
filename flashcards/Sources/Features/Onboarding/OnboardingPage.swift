import SwiftUI

/// One card of the onboarding stack: a title and the page's content, in the middle while they fit and
/// scrolling when they do not.
struct OnboardingPage<Content: View>: View {
    let title: String
    var message: String?
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                VStack(spacing: Theme.Spacing.xs) {
                    Text(title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    if let message {
                        Text(message)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                // Cards that fall into a box pass behind the words.
                .zIndex(1)
                content
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.vertical, Theme.Spacing.xl)
            .frame(maxWidth: .infinity)
        }
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.surface)
        .clipShape(.rect(cornerRadius: Theme.Radius.tray))
        .overlay { RoundedRectangle(cornerRadius: Theme.Radius.tray).strokeBorder(Theme.hairline) }
    }
}
