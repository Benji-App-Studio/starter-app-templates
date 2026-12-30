import SwiftUI

/// Nimbus on the left and a speech bubble with the question, its tail pointing at him: the top of
/// every quiz page.
struct MascotBubble: View {
    let text: String
    var art: Art = .nimbusClipboard
    @Environment(\.dynamicTypeSize) private var typeSize

    /// At accessibility text sizes Nimbus steps aside so the question gets the full width instead of
    /// a narrow column of one or two words per line; the bubble then drops its tail.
    private var showsMascot: Bool { !typeSize.isAccessibilitySize }

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            if showsMascot {
                art.image
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.mascotHead, height: Theme.Size.mascotHead)
                    .accessibilityHidden(true)
                    // Nimbus stays between two questions; only his words change.
                    .gustStill()
            }
            Text(text)
                .font(Theme.Typeface.question)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.sm + Theme.Spacing.xxs)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.answerRow, alignment: .leading)
                .background {
                    BubbleShape(tail: showsMascot ? .leading : .none, position: 0.4)
                        .fill(Theme.surface.raised)
                }
                .padding(.top, Theme.Spacing.xs)
                .accessibilityAddTraits(.isHeader)
                .gust()
        }
    }
}
