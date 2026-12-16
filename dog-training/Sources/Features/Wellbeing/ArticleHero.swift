import SwiftUI

/// The first article of a Wellbeing section as a full-colour card: the reading time and title in
/// white on the left, Biscuit on the right, each in its own column so they never overlap.
struct ArticleHero: View {
    let article: Article
    let fill: Color
    let isLocked: Bool

    var body: some View {
        HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("\(article.minutes) min read")
                    .font(Theme.Typeface.small.weight(.semibold))
                    .foregroundStyle(.white)
                Text(article.title)
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(article.summary)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(.white)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: Theme.Spacing.xs)
                Image(systemName: isLocked ? "crown.fill" : "arrow.right")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(isLocked ? Theme.onSun : Theme.onPaper)
                    .frame(width: Theme.Size.playDisc, height: Theme.Size.playDisc)
                    .background(isLocked ? Theme.sun : Theme.paper, in: .circle)
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Mascot(pose: article.pose, size: Theme.Size.heroTileArt)
                .offset(x: Theme.Spacing.xs, y: Theme.Spacing.xs)
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.heroTile, alignment: .leading)
        .background(fill, in: .rect(cornerRadius: Theme.Radius.card))
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
        .contentShape(.rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
        .accessibilityValue(isLocked ? "Included with a subscription" : "")
    }
}
