import SwiftUI

/// The page every logging flow uses: Back or Close, an accent title, scrolling content, and the
/// main button pinned at the bottom.
struct FlowPage<Content: View>: View {
    var title: String?
    var accent = Theme.accentInk
    var leading: FlowHeaderButton = .back
    let onLeading: () -> Void
    var buttonTitle: String? = "Next"
    var canContinue = true
    var onContinue: () -> Void = {}
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            FlowHeader(leading: leading, onLeading: onLeading)
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    if let title {
                        Text(title)
                            .font(Theme.Typeface.display)
                            .foregroundStyle(accent)
                            .accessibilityAddTraits(.isHeader)
                    }
                    content
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if let buttonTitle {
                    PrimaryButton(title: buttonTitle, isEnabled: canContinue, action: onContinue)
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.vertical, Theme.Spacing.sm)
                        .background(Theme.background)
                }
            }
        }
        .background(Theme.background)
    }
}
