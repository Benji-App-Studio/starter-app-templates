import SwiftUI

/// An article in Insights: cover on the left, title and length on the right.
struct ArticleCard: View {
    let article: Article

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(article.cover)
                .resizable()
                .scaledToFill()
                .frame(width: Theme.Size.articleThumb, height: Theme.Size.articleThumb)
                .clipShape(.rect(cornerRadius: Theme.Radius.row))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(article.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(article.summary)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                Text("\(article.minutes) min read")
                    .font(Theme.Typeface.small)
                    .foregroundStyle(Theme.faint)
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
        }
        .card(padding: Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }
}
