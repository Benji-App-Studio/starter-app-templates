import SwiftUI

/// The page every logging flow uses: Back or Close, an accent title, scrolling content, and a compact
/// pill in the flow's colour near the bottom. In a page turn the title and the rows are carried by the
/// wind; the header and the pill stand still. The sky behind belongs to `FlowHost`.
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
    @State private var isKeyboardUp = false

    var body: some View {
        ScrollView {
            GustStack(from: 0) {
                if let title {
                    Text(title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(accent)
                        .frame(maxWidth: .infinity, alignment: .leading)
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
        // A bar, so rows that scroll under the pill soften instead of being cut.
        .safeAreaBar(edge: .bottom, spacing: 0) {
            if let buttonTitle {
                footer(buttonTitle)
                    .gustStill()
            }
        }
        .under(FlowHeader(leading: leading, onLeading: onLeading))
        .watchKeyboard($isKeyboardUp)
    }

    private func footer(_ title: String) -> some View {
        PrimaryButton(title: title, tint: buttonTint, foreground: buttonForeground, isEnabled: canContinue, isCompact: true, action: onContinue)
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.sm)
            .frame(maxWidth: .infinity)
            // Beside the pill and not in a keyboard toolbar: that one lies over the pill and takes its taps.
            .overlay(alignment: .bottomTrailing) {
                if isKeyboardUp {
                    IconButton(title: "Hide keyboard", systemImage: "keyboard.chevron.compact.down", tint: Theme.ink) {
                        UIApplication.shared.endEditing()
                    }
                    .background(Theme.surface.raised, in: .circle)
                    .padding(.trailing, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.sm)
                }
            }
            // Over the keyboard there is little room, so the rows behind the pill are covered there.
            .background { if isKeyboardUp { Theme.background } }
            // Stops growing at the largest standard size, like every pinned control.
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}
