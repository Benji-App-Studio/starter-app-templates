import SwiftUI

/// Nimbus on the left and a speech bubble with the question, its tail pointing at him: the top of
/// every quiz page.
struct MascotBubble: View {
    let text: String
    var art: Art = .nimbusClipboard

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            art.image
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.mascotHead, height: Theme.Size.mascotHead)
                .accessibilityHidden(true)
            Text(text)
                .font(Theme.Typeface.question)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.sm + Theme.Spacing.xxs)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.answerRow, alignment: .leading)
                .background {
                    BubbleShape(position: 0.4)
                        .fill(Theme.surface)
                        .shadow(color: Theme.shadowAmbient, radius: 8, y: 3)
                }
                .padding(.top, Theme.Spacing.xs)
                .accessibilityAddTraits(.isHeader)
        }
    }
}
