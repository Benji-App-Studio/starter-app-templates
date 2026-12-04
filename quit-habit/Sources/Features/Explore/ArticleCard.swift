import SwiftUI

struct ArticleCard: View {
    let article: Article
    let isRead: Bool
    let isLocked: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            article.art.image
                .resizable()
                .scaledToFit()
                .frame(height: Theme.Size.exploreArt)
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)
            Text(article.title)
                .font(Theme.Typeface.labelStrong)
                .foregroundStyle(Theme.ink)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
            HStack {
                Text("\(article.minutes) min").font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                Spacer()
                if isLocked {
                    LockBadge()
                } else if isRead {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.mint).accessibilityLabel("Read")
                }
            }
        }
        .frame(width: Theme.Size.exploreCard, height: Theme.Size.exploreCard * 1.45)
        .card(padding: Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }
}
