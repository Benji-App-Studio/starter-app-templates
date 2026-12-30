import SwiftUI

/// A chat page over the sky and hills: Nimbus (and Pip) standing on the hill at the bottom, their
/// lines in speech bubbles above them, a white pill to move on. Large type scrolls.
struct ChatStep: View {
    var showsBrand = false
    let lines: [ChatLine]
    let art: Art
    var artHeight = Theme.Size.hero
    var buttonTitle = "Continue"
    let onContinue: () -> Void

    var body: some View {
        ViewThatFits(in: .vertical) {
            scene
            ScrollView { scene }
                .scrollBounceBehavior(.basedOnSize)
        }
        .footerButton(buttonTitle, tint: Theme.surface, foreground: Theme.ink, action: onContinue)
    }

    private var scene: some View {
        VStack(spacing: Theme.Spacing.lg) {
            if showsBrand {
                BrandHeader()
                    .gust()
            }
            Spacer(minLength: Theme.Spacing.md)
            VStack(spacing: Theme.Spacing.section) {
                ForEach(Array(lines.enumerated()), id: \.element.id) { index, line in
                    ChatBubble(line: line, isTrailing: lines.count > 1 && index.isMultiple(of: 2))
                        .padding(.leading, lines.count > 1 && index.isMultiple(of: 2) ? Theme.Spacing.section * 2 : 0)
                        .padding(.trailing, lines.count > 1 && !index.isMultiple(of: 2) ? Theme.Spacing.section * 2 : 0)
                        .gust(1 + index * 2)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            art.image
                .resizable()
                .scaledToFit()
                .frame(maxHeight: artHeight)
                .padding(.horizontal, Theme.Spacing.gutter)
                .accessibilityHidden(true)
                .gust(3)
        }
        .frame(maxWidth: .infinity)
    }
}
