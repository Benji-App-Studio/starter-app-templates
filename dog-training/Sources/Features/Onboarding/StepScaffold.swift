import SwiftUI

/// The layout every question shares: the title, the answers under it in a scroll view, and a fixed foot with
/// Continue at the same height on every question and, over it, a link where one is needed.
struct StepScaffold<Content: View>: View {
    let title: String
    var subtitle: String?
    var isReady = true
    var link: String?
    var onLink: () -> Void = {}
    let onNext: () -> Void
    @ViewBuilder let content: Content

    /// The button of the last question was coral; this one starts so and then takes its own colour.
    @State private var hasArrived = false

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                VStack(spacing: Theme.Spacing.xs) {
                    Text(title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    if let subtitle {
                        Text(subtitle)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .comesIn(0)
                content
                    .comesIn(1)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.lg)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            SceneFootBar {
                if let link {
                    LinkButton(title: link, color: Theme.accent, action: onLink)
                        .transition(Unfold())
                }
                PrimaryButton(title: "Continue", isEnabled: isReady || !hasArrived, showsChevron: true) {
                    if isReady { onNext() }
                }
            }
            .motion(Motion.unfold, value: link)
        }
        .onAppear { hasArrived = true }
    }
}
