import SwiftUI

/// The rank reveal after Finish: the best new rank as a big crest in light rays, the tier name in its
/// colour, a ladder of pips showing how far up it sits, then every other exercise that ranked up.
struct FinishRankPage: View {
    let changes: [RankUp]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var revealed = false

    var body: some View {
        ScrollView {
            if let top = changes.first {
                VStack(spacing: Theme.Spacing.lg) {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Text(top.name)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.onHero)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                        Text(top.to.title.uppercased())
                            .font(Theme.Typeface.splash)
                            .foregroundStyle(top.to.ranksTint)
                            .lineLimit(1)
                            .minimumScaleFactor(Theme.Fit.number)
                        Text(top.from.map { "Up from \($0.title)" } ?? "Your first rank")
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.onHeroMuted)
                    }
                    .padding(.top, Theme.Spacing.section)
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isHeader)

                    TierPips(tier: top.to)

                    ZStack {
                        RayBurst(tint: top.to.ranksTint)
                        RankCrest(tier: top.to, size: Theme.Size.rankHero)
                            .scaleEffect(revealed || reduceMotion ? 1 : 0.6)
                            .opacity(revealed ? 1 : 0)
                    }
                    .frame(height: Theme.Size.rankHero + Theme.Spacing.section * 2)

                    if changes.count > 1 {
                        VStack(spacing: 0) {
                            ForEach(changes.dropFirst()) { change in
                                RankUpRow(change: change)
                                if change.id != changes.last?.id { TableDivider() }
                            }
                        }
                        .cardBackground()
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.lg)
            }
        }
        .scrollIndicators(.hidden)
        .onAppear {
            withAnimation(reduceMotion ? Motion.quick : Motion.reveal) { revealed = true }
        }
    }
}

/// Eight small hexagons, one per tier, lit up to `tier`.
struct TierPips: View {
    let tier: RankTier

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs + Theme.Spacing.hair) {
            ForEach(RankTier.allCases) { step in
                Image(systemName: "hexagon.fill")
                    .font(Theme.Icon.row)
                    .foregroundStyle(step <= tier ? tier.ranksTint : Theme.onHero.opacity(Theme.Opacity.tint))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Tier \(tier.rawValue) of \(RankTier.allCases.count)")
    }
}
