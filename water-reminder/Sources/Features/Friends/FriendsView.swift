import SwiftUI

/// Who floats with you, who comes next, and the four friends you can win.
struct FriendsView: View {
    let book: DayBook
    let onJump: (Critter) -> Void
    @Environment(AppModel.self) private var model
    @Environment(DayClock.self) private var clock
    @Environment(HydrationSettings.self) private var settings
    @Environment(Rewards.self) private var rewards
    @Environment(Navigator.self) private var navigator
    @Environment(WaterBody.self) private var water
    @Environment(\.dynamicTypeSize) private var textSize

    private var today: DayIntake { book.day(clock.today, today: clock.today) }
    private var waiting: Critter? { rewards.nextDaily }
    private var needsPro: Bool { rewards.needsPro(isPro: model.entitled) }

    var body: some View {
        Page(title: "Friends") {
            if waiting != nil { nextCard }
            Card {
                CardTitle("In your water")
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: textSize.isAccessibilitySize ? 2 : 3),
                          spacing: Theme.Spacing.md) {
                    ForEach(CritterCatalog.all.filter(rewards.isCollected)) { tile($0) }
                }
            }
            CardTitle("Ten days, one friend").padding(.top, Theme.Spacing.xs)
            ForEach(ChallengeCatalog.all) { challenge in
                Button { navigator.sheet = .challenge(challenge) } label: { row(challenge) }
                    .buttonStyle(SinkStyle())
            }
        }
    }

    private var nextCard: some View {
        Card(padding: Theme.Spacing.md) {
            HStack(spacing: Theme.Spacing.md) {
                if !textSize.isAccessibilitySize {
                    FloatingFriend(critter: nil, waterLine: 0.55)
                        .frame(width: 92, height: 92)
                        .background(Theme.air)
                        .clipShape(.rect(cornerRadius: Theme.Radius.tile))
                }
                VStack(alignment: .leading, spacing: 2) {
                    CardTitle(canCome ? "Someone wants to swim" : "This ring is free")
                    Text(nextText).font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            if needsPro {
                MainButton(title: "See Pro", ground: .card) { navigator.askPrice(.friends, water: water) }
            } else if canCome {
                MainButton(title: "Let them in", ground: .card) {
                    if let critter = rewards.collectNext(today: clock.today) { onJump(critter) }
                }
            }
        }
    }

    private var canCome: Bool { !needsPro && rewards.canCollect(today: clock.today, goalMet: today.isComplete) }

    private var nextText: String {
        if needsPro { return "Your four free friends are all here. With Pro the other 12 can come, one for each full glass." }
        if canCome { return "Your glass is full today, so a new friend may come in." }
        if rewards.lastCollectDay == clock.today { return "One friend came today. The next one can come tomorrow, when the glass is full." }
        return "Fill today's glass and a new friend comes in. \(Volume.amount(today.remainingMl, in: settings.unit)) to go."
    }

    private func tile(_ critter: Critter) -> some View {
        let isActive = rewards.activeCritterID == critter.id
        return Button { if !isActive { rewards.activeCritterID = critter.id; onJump(critter) } } label: {
            VStack(spacing: Theme.Spacing.xs) {
                FloatingFriend(critter: critter)
                    .aspectRatio(0.92, contentMode: .fit)
                    .background(Theme.well)
                    .clipShape(.rect(cornerRadius: Theme.Radius.tile))
                    .overlay {
                        if isActive { RoundedRectangle(cornerRadius: Theme.Radius.tile).strokeBorder(Theme.accent, lineWidth: 3) }
                    }
                Text(critter.name)
                    .font(Theme.Typeface.small.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(2, reservesSpace: true)
            }
            .contentShape(.rect)
        }
        .buttonStyle(SinkStyle())
        .accessibilityValue(isActive ? "Floats with you" : "")
        .accessibilityHint(isActive ? "" : "Floats with you on Today")
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }

    private func row(_ challenge: Challenge) -> some View {
        let layout = textSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm)) : AnyLayout(HStackLayout(spacing: Theme.Spacing.md))
        return layout {
            FloatingFriend(critter: challenge.critter)
                .frame(width: 92, height: 92)
                .background(Theme.well)
                .clipShape(.rect(cornerRadius: Theme.Radius.tile))
            VStack(alignment: .leading, spacing: 2) {
                Text(challenge.title).font(Theme.Typeface.heading).foregroundStyle(Theme.ink)
                Text(challenge.tagline).font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
                if let status = status(challenge) {
                    Text(status).font(Theme.Typeface.small.weight(.bold)).foregroundStyle(Theme.accent).padding(.top, 2)
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(Theme.secondary)
        }
        .padding(Theme.Spacing.md)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
    }

    private func status(_ challenge: Challenge) -> String? {
        if rewards.challengeID == challenge.id, let start = rewards.challengeStart {
            switch ChallengeJudge.state(challenge: challenge, start: start, today: clock.today, book: book) {
            case .running(let day, _): return "Day \(day) of \(ChallengeCatalog.days)"
            case .missed: return "A day was missed"
            case .finished: return "Done. Let them in"
            }
        }
        return rewards.isFinished(challenge) ? "Done" : nil
    }
}
