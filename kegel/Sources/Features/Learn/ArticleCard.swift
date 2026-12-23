import SwiftUI

/// An article in the Learn grid: the bronze cover, the category, the title and the reading time.
/// Locked premium articles carry a small gold padlock on the cover.
struct ArticleCard: View {
    let article: Article
    let isLocked: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            ArtPlate(name: article.cover, height: Theme.Size.gridCover, radius: Theme.Radius.row)
                .overlay(alignment: .bottomLeading) {
                    if isLocked {
                        Label("Premium", systemImage: "lock.fill")
                            .font(Theme.Typeface.badge)
                            .foregroundStyle(Theme.onGold)
                            .padding(.horizontal, Theme.Spacing.xs)
                            .padding(.vertical, Theme.Spacing.xxs / 2)
                            .background(Theme.gold, in: .capsule)
                            .padding(Theme.Spacing.xs)
                            .dynamicTypeSize(...Theme.illustrationTypeLimit)
                    }
                }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(article.category.rawValue)
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(Theme.accent)
                Text(article.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Text("\(article.minutes) min read")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .padding(.horizontal, Theme.Spacing.xxs)
            .padding(.bottom, Theme.Spacing.xxs)
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .contentShape(.rect(cornerRadius: Theme.Radius.row))
        .accessibilityElement(children: .combine)
        .accessibilityValue(isLocked ? "Premium" : "")
    }
}
