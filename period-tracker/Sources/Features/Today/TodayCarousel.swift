import SwiftUI

/// The horizontal row of cards under the hero: the cycle-day ring, reads for this phase and
/// "Explore more".
struct TodayCarousel: View {
    let math: CycleMath
    let onCycleDay: () -> Void
    let onArticle: (Article) -> Void
    let onExplore: () -> Void

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.sm) {
                Button(action: onCycleDay) {
                    CycleDayCard(math: math)
                }
                .buttonStyle(PressStyle())
                ForEach(ArticleLibrary.forPhase(math.info(for: .now).phase)) { article in
                    Button { onArticle(article) } label: {
                        ArticleTile(article: article, width: Theme.Size.carouselCard)
                    }
                    .buttonStyle(PressStyle())
                }
                Button(action: onExplore) {
                    VStack(spacing: Theme.Spacing.xs) {
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.title)
                            .foregroundStyle(Theme.accent)
                        Text("Explore more")
                            .font(Theme.Typeface.caption.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                    }
                    .frame(width: Theme.Size.carouselCard * 0.75, height: Theme.Size.carouselCard)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                }
                .buttonStyle(PressStyle())
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .scrollIndicators(.hidden)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
