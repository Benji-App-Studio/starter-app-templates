import SwiftUI

/// Below the fold on Home: today's tip, the challenges and the tips library.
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
            SectionTitle(title: "Tips for today", done: tips.filter(rewards.isRead).count, total: tips.count, action: onTipsLibrary)
            Button { onTip(featured) } label: {
                TipCard(tip: featured, isRead: rewards.isRead(featured), large: true)
                    .frame(height: Theme.Size.tipCardHeight)
            }
            .buttonStyle(PressStyle())

            SectionTitle(title: "Ten-day challenges", done: CritterCatalog.challenge.filter(rewards.isCollected).count,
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
                    Image("tip-jar").resizable().scaledToFill().frame(width: 72, height: 72).clipShape(.circle)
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

    private func status(_ challenge: Challenge) -> String? {
        if rewards.activeChallenge?.id == challenge.id { return "IN PROGRESS" }
        if rewards.isFinished(challenge) { return "COMPLETED" }
        return isPro ? nil : "PRO"
    }
}
