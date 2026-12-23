import SwiftUI

/// An article in a list: a small cover, the title and an arrow.
struct ArticleRow: View {
    let article: Article

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(article.art ?? Art.miraFront)
                .resizable()
                .scaledToFill()
                .frame(width: Theme.Size.thumb, height: Theme.Size.thumb)
                .background(article.tint.color)
                .clipShape(.rect(cornerRadius: Theme.Radius.small))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(article.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                Text("\(article.minutes) min read")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "arrow.right")
                .font(.footnote.weight(.bold))
                .foregroundStyle(Theme.onAccent)
                .frame(width: 32, height: 32)
                .background(Theme.accent, in: .circle)
                .accessibilityHidden(true)
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        .contentShape(.rect(cornerRadius: Theme.Radius.row))
    }
}
