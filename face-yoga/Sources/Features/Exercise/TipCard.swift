import SwiftUI

/// A beauty tip: the cover with its tag, then the title.
struct TipCard: View {
    let article: Article
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                Image(article.art ?? Art.tipMoisturizer)
                    .resizable()
                    .scaledToFill()
                    .frame(width: Theme.Size.tipCard, height: 150)
                    .clipped()
                    .overlay(alignment: .bottomLeading) {
                        Pill(text: article.tag, fill: Theme.accent, ink: Theme.onAccent).padding(Theme.Spacing.xs)
                    }
                    .accessibilityHidden(true)
                Text(article.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2, reservesSpace: true)
                    .padding(Theme.Spacing.sm)
            }
            .frame(width: Theme.Size.tipCard, alignment: .leading)
            .background(Theme.surface)
            .clipShape(.rect(cornerRadius: Theme.Radius.card))
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
    }
}
