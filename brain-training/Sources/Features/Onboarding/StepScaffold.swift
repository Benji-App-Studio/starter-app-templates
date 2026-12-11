import SwiftUI

/// The layout every question shares: title and subtitle, scrolling content, and a fixed action
/// area above the home indicator.
struct StepScaffold<Content: View, Footer: View>: View {
    let title: String
    var subtitle: String?
    var centered = false
    /// False on single-choice steps: no Continue, so no footer bar painting over the last option.
    var hasFooter = true
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer

    var body: some View {
        ScrollView {
            VStack(alignment: centered ? .center : .leading, spacing: Theme.Spacing.xl) {
                VStack(alignment: centered ? .center : .leading, spacing: Theme.Spacing.xs) {
                    Text(title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    if let subtitle {
                        Text(subtitle)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .multilineTextAlignment(centered ? .center : .leading)
                .frame(maxWidth: .infinity, alignment: centered ? .center : .leading)
                content
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .statusBarScrim()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if hasFooter {
                VStack(spacing: Theme.Spacing.xs) { footer }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.sm)
                    .padding(.bottom, Theme.Spacing.xs)
                    .dynamicTypeSize(...Theme.denseTypeLimit)
                    .background(Theme.background)
            }
        }
    }
}
