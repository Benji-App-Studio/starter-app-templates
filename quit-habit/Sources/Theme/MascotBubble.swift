import SwiftUI

/// Nimbus's head on the left and a speech bubble with the question: the top of every quiz page.
struct MascotBubble: View {
    let text: String
    var art: Art = .nimbusClipboard

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            art.image
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.mascotHead, height: Theme.Size.mascotHead)
            Text(text)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(Theme.Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.bubble))
                .accessibilityAddTraits(.isHeader)
        }
    }
}
