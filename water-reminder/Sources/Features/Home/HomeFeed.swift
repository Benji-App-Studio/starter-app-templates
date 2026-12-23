import SwiftUI

/// Below the fold on Home: today's tip on its stack of peeking cards, the challenges and the tips
/// library.
struct HomeFeed: View {
    let today: String
    let isPro: Bool
    let onTip: (Tip) -> Void
    let onTipsLibrary: () -> Void
    let onChallenge: (Challenge) -> Void

    @Environment(Rewards.self) private var rewards

    var body: some View {
        let tips = TipCatalog.today(today)
        let featured = tips.first { !rewards.isRead($0) } ?? tips[0]
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Button { onTip(featured) } label: {
                TipCard(tip: featured, isRead: rewards.isRead(featured), large: true)
                    .frame(height: Theme.Size.tipCardHeight)
                    .background(alignment: .bottom) { peekingLayers(tips: tips, featured: featured) }
                    .padding(.bottom, Theme.Spacing.md)
            }
            .buttonStyle(PressStyle())
            Button(action: onTipsLibrary) {
                HStack(spacing: Theme.Spacing.sm) {
                    CountChip(done: tips.filter(rewards.isRead).count, total: tips.count)
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Today's tips").font(Theme.Typeface.title3).foregroundStyle(Theme.ink)
                        Text("SEE ALL").font(Theme.Typeface.tinyLabel).tracking(0.8).foregroundStyle(Theme.accentInk)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(minHeight: Theme.Size.hit)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())

            SectionTitle(title: "10-day challenges", done: CritterCatalog.challenge.filter(rewards.isCollected).count,
                         total: ChallengeCatalog.all.count)
                .padding(.top, Theme.Spacing.xl)
            ForEach(ChallengeCatalog.all) { challenge in
                Button { onChallenge(challenge) } label: {
                    ChallengeCard(challenge: challenge, status: status(challenge))
                }
                .buttonStyle(PressStyle())
            }

            Button(action: onTipsLibrary) {
                HStack(spacing: Theme.Spacing.md) {
                    Text(TipCatalog.all.count.formatted())
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(.white)
                        .frame(width: 52, height: 52)
                        .background(Theme.accent, in: .circle)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("All tips").font(Theme.Typeface.title3).foregroundStyle(Theme.ink)
                        Text("SEE ALL").font(Theme.Typeface.tinyLabel).foregroundStyle(Theme.accentInk)
                    }
                    Spacer()
                    Image(decorative: "tip-jar").resizable().scaledToFill().frame(width: 72, height: 72).clipShape(.circle)
                }
                .padding(Theme.Spacing.md)
                .background(Theme.accentWash, in: .rect(cornerRadius: Theme.Radius.card))
            }
            .buttonStyle(PressStyle())
            .padding(.top, Theme.Spacing.xl)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.section)
    }

    /// The day's other tips peek out under the featured card, each a little narrower, in its own tint.
    private func peekingLayers(tips: [Tip], featured: Tip) -> some View {
        let others = tips.filter { $0.id != featured.id }.prefix(2)
        return ZStack(alignment: .bottom) {
            ForEach(Array(others.enumerated()).reversed(), id: \.element.id) { index, tip in
                let inset = Theme.Spacing.md * CGFloat(index + 1)
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .fill(Color(light: tip.tint, dark: tip.tint).opacity(0.5))
                    .padding(.horizontal, inset)
                    .offset(y: Theme.Spacing.xs * CGFloat(index + 1))
            }
        }
        .accessibilityHidden(true)
    }

    private func status(_ challenge: Challenge) -> String? {
        if rewards.activeChallenge?.id == challenge.id { return "IN PROGRESS" }
        if rewards.isFinished(challenge) { return "COMPLETED" }
        return isPro ? nil : "PRO"
    }
}
