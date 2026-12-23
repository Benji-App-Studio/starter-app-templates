import SwiftUI

struct ArticleCard: View {
    @Environment(\.dynamicTypeSize) private var typeSize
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
                .lineLimit(typeSize.isAccessibilitySize ? nil : 3)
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
        .modifier(ArticleCardSizing(isAccessibilitySize: typeSize.isAccessibilitySize))
        .card(padding: Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }
}
