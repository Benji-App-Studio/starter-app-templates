import SwiftUI

/// The big card at the top of Learn: one article's cover across the width, its title set on the
/// dark plinth under a soft fade.
struct FeaturedArticleCard: View {
    let article: Article
    let isLocked: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ArtPlate(name: article.cover, height: Theme.Size.feature, radius: 0)
                .overlay(alignment: .bottom) {
                    LinearGradient(colors: [Theme.stage.opacity(0), Theme.stage], startPoint: .top, endPoint: .bottom)
                        .frame(height: Theme.Size.feature / 2)
                }
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack(spacing: Theme.Spacing.xs) {
                    Text("Featured")
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(Theme.onAccent)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .padding(.vertical, Theme.Spacing.xxs / 2)
                        .background(Theme.accent, in: .capsule)
                    Text("\(article.category.rawValue) · \(article.minutes) min read")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.onStage.opacity(0.7))
                    if isLocked {
                        Image(systemName: "lock.fill")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.gold)
                    }
                }
                Text(article.title)
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.onStage)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(article.summary)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.onStage.opacity(0.7))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(Theme.Spacing.md)
            .padding(.top, -Theme.Spacing.xl)
        }
        .background(Theme.stage)
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
        .contentShape(.rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
        .accessibilityValue(isLocked ? "Premium" : "")
    }
}
