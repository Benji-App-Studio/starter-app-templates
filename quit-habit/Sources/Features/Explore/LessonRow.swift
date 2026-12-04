import SwiftUI

struct LessonRow: View {
    let article: Article
    let isRead: Bool
    let isLocked: Bool

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            article.art.image
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.tile, height: Theme.Size.tile)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(article.title).font(Theme.Typeface.labelStrong).foregroundStyle(Theme.ink).multilineTextAlignment(.leading)
                Text(isRead ? "Read" : "Begin · \(article.minutes) min").font(Theme.Typeface.caption).foregroundStyle(isRead ? Theme.mint : Theme.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if isLocked { LockBadge() } else {
                Image(systemName: "chevron.right").foregroundStyle(Theme.muted)
            }
        }
        .card(padding: Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }
}
