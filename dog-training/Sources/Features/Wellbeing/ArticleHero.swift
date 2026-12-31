import SwiftUI

/// The first article of a Wellbeing section: Biscuit in the bathroom or the bedroom, really having his
/// bath or his nap, with the title under the picture.
struct ArticleHero: View {
    let article: Article
    let isLocked: Bool

    var body: some View {
        VStack(spacing: 0) {
            SceneStage(scenes: [article.pose.scene], place: article.pose.spot, pose: article.pose, size: 170)
                .frame(height: Theme.Size.heroTile)
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(article.title)
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                    Text(article.summary)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                    Text("\(article.minutes) min read")
                        .font(Theme.Typeface.small)
                        .foregroundStyle(Theme.muted)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                if isLocked {
                    ProCrown()
                } else {
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.muted)
                        .accessibilityHidden(true)
                }
            }
            .padding(Theme.Spacing.md)
        }
        .background(Theme.surface)
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
        .contentShape(.rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
        .accessibilityValue(isLocked ? "Included with a subscription" : "")
    }
}
