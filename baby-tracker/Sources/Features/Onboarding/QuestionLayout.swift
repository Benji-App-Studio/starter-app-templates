import SwiftUI

/// The frame every question shares: a back chevron, a large serif title, an optional subtitle, then the
/// content and its buttons in one scrolling column. Buttons sit after the content, as in a paper form,
/// so the keyboard never lifts them over the fields.
struct QuestionLayout<Content: View>: View {
    let title: String
    var subtitle: String?
    @ViewBuilder let content: Content
    @Environment(\.onboardingBack) private var back

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(back: back?.action)
            scroll
        }
    }

    private var scroll: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Text(title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    if let subtitle {
                        Text(subtitle)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.bottom, subtitle == nil ? Theme.Spacing.section + Theme.Spacing.xs : Theme.Spacing.xl)
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.lg)
            .padding(.bottom, Theme.Spacing.section)
        }
        .scrollDismissesKeyboard(.interactively)
        .clipped()
    }
}
