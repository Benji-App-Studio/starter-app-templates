import SwiftUI

/// A tinted tile with an article title and a small Posy, for carousels.
struct ArticleTile: View {
    let article: Article
    var width: CGFloat = Theme.Size.articleCard

    var body: some View {
        ZStack(alignment: .topLeading) {
            article.color
            Mascot(pose: article.pose, size: width * 0.5)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .padding(Theme.Spacing.xxs)
            Text(article.title)
                .font(Theme.Typeface.caption.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.leading)
                .lineLimit(4)
                .padding(Theme.Spacing.sm)
                .frame(maxWidth: width * 0.8, alignment: .leading)
        }
        .frame(width: width, height: width)
        .clipShape(.rect(cornerRadius: Theme.Radius.row))
        // A fixed-size tile: past this size the title can't fit; VoiceOver reads it whole.
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(article.title)
        .accessibilityAddTraits(.isButton)
    }
}
