import SwiftUI

/// The page every logging flow uses: Back or Close, an accent title, scrolling content, and a
/// compact pill in the flow's colour near the bottom.
struct FlowPage<Content: View>: View {
    var title: String?
    var accent = Theme.accentInk
    /// The pill's fill and label; each flow has its own (mint craving, sun check-in, coral challenge).
    var buttonTint = Theme.accent
    var buttonForeground = Theme.onAccent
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
                    PrimaryButton(title: buttonTitle, tint: buttonTint, foreground: buttonForeground, isEnabled: canContinue, isCompact: true, action: onContinue)
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.top, Theme.Spacing.md)
                        .padding(.bottom, Theme.Spacing.sm)
                        .frame(maxWidth: .infinity)
                        // A solid backing so nothing shows through the pill (a disabled pill is
                        // translucent), with a short fade above it so content doesn't stop at a hard edge.
                        .background {
                            Theme.background.ignoresSafeArea()
                        }
                        .background(alignment: .top) {
                            LinearGradient(colors: [Theme.background.opacity(0), Theme.background], startPoint: .top, endPoint: .bottom)
                                .frame(height: Theme.Spacing.xl)
                                .offset(y: -Theme.Spacing.xl)
                                .allowsHitTesting(false)
                        }
                }
            }
        }
        .background(Theme.background)
        .keyboardDone()
    }
}
