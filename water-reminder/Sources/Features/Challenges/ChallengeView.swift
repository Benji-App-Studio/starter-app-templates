import SwiftUI

/// One challenge, from the offer to the friend who comes at the end.
struct ChallengeView: View {
    let challenge: Challenge
    let book: DayBook
    let onLocked: () -> Void
    let onJump: (Critter) -> Void
    @Environment(AppModel.self) private var model
    @Environment(DayClock.self) private var clock
    @Environment(Rewards.self) private var rewards
    @Environment(\.dismiss) private var dismiss
    @State private var asksSwitch = false
    @State private var asksStop = false

    private var state: ChallengeState? {
        guard rewards.challengeID == challenge.id, let start = rewards.challengeStart else { return nil }
        return ChallengeJudge.state(challenge: challenge, start: start, today: clock.today, book: book)
    }

    var body: some View {
        SheetPage(title: challenge.title, note: challenge.tagline) {
            FloatingFriend(critter: challenge.critter, waterLine: 0.76)
                .frame(height: 220)
                .frame(maxWidth: .infinity)
                .background(Theme.well)
                .clipShape(.rect(cornerRadius: Theme.Radius.card))
            if let state, let start = rewards.challengeStart { progress(state, start) }
            Card {
                Text(challenge.intro).font(Theme.Typeface.body).foregroundStyle(Theme.ink)
                RowLine()
                ForEach(challenge.benefits, id: \.self) { benefit in
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                        Image(systemName: benefit.symbol).foregroundStyle(Theme.accent).frame(width: 28)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(benefit.title).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                            Text(benefit.text).font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        } foot: {
            foot
        }
    }

    private func progress(_ state: ChallengeState, _ start: String) -> some View {
        Card(spacing: Theme.Spacing.sm) {
            CardTitle(title(state))
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 5), spacing: 6) {
                ForEach(0..<ChallengeCatalog.days, id: \.self) { index in
                    let key = DayKey.adding(index, to: start)
                    let kept = key <= clock.today && ChallengeJudge.isKept(key, challenge: challenge, today: clock.today, book: book)
                    VStack(spacing: 2) {
                        SmallGlass(share: kept ? 1 : 0, isDim: key > clock.today).frame(height: 36)
                        Text("\(index + 1)").font(.caption2.weight(.bold)).foregroundStyle(Theme.secondary)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Day \(index + 1)")
                    .accessibilityValue(kept ? "Done" : key < clock.today ? "Missed" : "Open")
                }
            }
            Text(challenge.rule.summary).font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
        }
    }

    private func title(_ state: ChallengeState) -> String {
        switch state {
        case .running(let day, let done): done ? "Day \(day) is done" : "Day \(day) of \(ChallengeCatalog.days)"
        case .missed(let day): "\(DayKey.date(for: day).formatted(.dateTime.month(.wide).day())) was missed"
        case .finished: "Ten days done"
        }
    }

    @ViewBuilder private var foot: some View {
        switch state {
        case .finished:
            MainButton(title: "Let \(firstName) in", ground: .card) {
                rewards.finishChallenge()
                rewards.activeCritterID = challenge.critterID
                dismiss()
                onJump(challenge.critter)
            }
        case .running:
            QuietButton(title: "Stop this challenge", color: Theme.danger) { asksStop = true }
                .confirmationDialog("Stop \(challenge.title)?", isPresented: $asksStop, titleVisibility: .visible) {
                    Button("Stop", role: .destructive) { rewards.giveUpChallenge(); dismiss() }
                } message: {
                    Text("The days so far do not count for the next try.")
                }
        case .missed:
            MainButton(title: "Start again today", ground: .card) { rewards.start(challenge, today: clock.today) }
        case nil:
            MainButton(title: startTitle, ground: .card, action: start)
                .confirmationDialog("Change the challenge?", isPresented: $asksSwitch, titleVisibility: .visible) {
                    Button("Start \(challenge.title)", role: .destructive) { rewards.start(challenge, today: clock.today) }
                } message: {
                    Text("\(rewards.activeChallenge?.title ?? "The other one") is running. It ends when this one starts.")
                }
        }
    }

    private var firstName: String { challenge.critter.name.split(separator: " ").last.map(String.init) ?? challenge.critter.name }

    private var startTitle: String {
        if !model.entitled { return "Start with Pro" }
        return rewards.isFinished(challenge) ? "Do it again" : "Start today"
    }

    private func start() {
        guard model.entitled else { return onLocked() }
        if rewards.activeChallenge != nil { asksSwitch = true } else { rewards.start(challenge, today: clock.today) }
    }
}
