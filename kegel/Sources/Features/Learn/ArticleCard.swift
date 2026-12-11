import SwiftUI

/// An article in the Learn list: cover on the left, title and time on the right, a lock when it's
/// premium and locked.
struct ArticleCard: View {
    let article: Article
    let isLocked: Bool

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            ArtPlate(name: article.cover, height: Theme.Size.thumb, radius: Theme.Radius.small)
                .frame(width: Theme.Size.thumb)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(article.category.rawValue.uppercased())
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(Theme.accent)
                Text(article.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                Text("\(article.minutes) min read")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if isLocked {
                Image(systemName: "lock.fill")
                    .foregroundStyle(Theme.gold)
                    .accessibilityLabel("Premium")
            }
        }
        .card(padding: Theme.Spacing.sm)
        .contentShape(.rect(cornerRadius: Theme.Radius.card))
    }
}
