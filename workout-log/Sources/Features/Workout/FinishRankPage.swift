import SwiftUI

/// The rank reveal after Finish: the best new rank falls in edge over edge like a thrown medal, settles,
/// and a band of light runs over it while the pips of the ladder light one by one. Under it, every other
/// exercise that ranked up.
struct FinishRankPage: View {
    let changes: [RankUp]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var landed = false
    @State private var settled = false

    var body: some View {
        FilledPage {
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
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isHeader)
                    .racked()

                    TierPips(tier: top.to, isLit: settled)
                        .racked(1)

                    crest(top.to)
                        .frame(height: Theme.Size.rankHero + Theme.Spacing.section * 2)
                        .racked(2)

                    if changes.count > 1 {
                        VStack(spacing: 0) {
                            ForEach(changes.dropFirst()) { change in
                                RankUpRow(change: change)
                                if change.id != changes.last?.id { TableDivider() }
                            }
                        }
                        .cardBackground()
                        .racked(3)
                    }
                }
            }
        }
        .task {
            try? await Task.sleep(for: Motion.beforeMoment)
            withAnimation(Motion.reduced(Motion.crest, reduceMotion: reduceMotion)) { landed = true }
            try? await Task.sleep(for: Motion.crestFalls)
            settled = true
        }
        .sensoryFeedback(.impact(weight: .heavy), trigger: settled)
    }

    private func crest(_ tier: RankTier) -> some View {
        ZStack {
            RayBurst(tint: tier.ranksTint)
                .opacity(settled ? 1 : 0)
                .animation(Motion.fill, value: settled)
            RankCrest(tier: tier, size: Theme.Size.rankHero)
                .overlay {
                    ShineBand(isRunning: settled)
                        .mask { RankCrest(tier: tier, size: Theme.Size.rankHero) }
                }
                .rotation3DEffect(.degrees(landed || reduceMotion ? 0 : -900), axis: (x: 1, y: 0.12, z: 0), perspective: 0.4)
                .visualEffect { [landed, reduceMotion] effect, _ in
                    effect.offset(y: landed || reduceMotion ? 0 : -640)
                }
                .opacity(landed || !reduceMotion ? 1 : 0)
        }
    }
}
