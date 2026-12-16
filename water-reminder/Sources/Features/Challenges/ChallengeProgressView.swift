import SwiftUI

/// The running challenge from Home's pill: ten day dots, today's status, and a way out.
struct ChallengeProgressView: View {
    let challenge: Challenge
    let start: String
    let today: String
    let state: ChallengeState?
    let drinksByDay: [String: [Drink]]
    let goalByDay: [String: Int]
    let fallbackGoal: Int

    @Environment(Rewards.self) private var rewards
    @Environment(HydrationSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss
    @State private var confirmsGiveUp = false
    @State private var gaveUp = 0

    var body: some View {
        let tint = Color(light: challenge.color, dark: challenge.color)
        VStack(spacing: Theme.Spacing.lg) {
            HStack {
                Spacer()
                CloseButton { dismiss() }
            }
            Image(decorative: challenge.critter.imageName).resizable().scaledToFit().frame(height: 150)
            Text(challenge.title).font(Theme.Typeface.title).foregroundStyle(Theme.ink)
            Text(headline).font(Theme.Typeface.callout).foregroundStyle(Theme.secondary).multilineTextAlignment(.center)
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(0..<ChallengeCatalog.days, id: \.self) { offset in
                    let day = DayKey.adding(offset, to: start)
                    let kept = day <= today && ChallengeJudge.isKept(day, challenge: challenge, drinksByDay: drinksByDay,
                                                                      goalByDay: goalByDay, fallbackGoal: fallbackGoal)
                    Circle()
                        .fill(kept ? tint : (day < today ? Theme.destructive.opacity(0.4) : Theme.surface))
                        .overlay(Circle().strokeBorder(day == today ? tint : .clear, lineWidth: 2))
                        .overlay(Text("\(offset + 1)").font(Theme.Typeface.caption2).foregroundStyle(kept ? .white : Theme.secondary))
                        .frame(width: 28, height: 28)
                        .accessibilityLabel("Day \(offset + 1), \(kept ? "done" : day < today ? "missed" : "to do")")
                }
            }
            Text(challenge.rule.summary).font(Theme.Typeface.subheadline.weight(.semibold)).foregroundStyle(tint)
                .multilineTextAlignment(.center)
            Spacer()
            if case .missed = state {
                PillButton(title: "TRY AGAIN") {
                    rewards.start(challenge, today: today)
                    dismiss()
                }
            }
            TextAction(title: "GIVE UP CHALLENGE", color: Theme.destructive) { confirmsGiveUp = true }
                .confirmationDialog("Give up \(challenge.title)?", isPresented: $confirmsGiveUp, titleVisibility: .visible) {
                    Button("Give up", role: .destructive) {
                        gaveUp += 1
                        rewards.giveUpChallenge()
                        dismiss()
                    }
                }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.md)
        .background(Theme.background)
        .haptic(.warning, trigger: gaveUp, enabled: settings.haptics)
    }

    private var headline: String {
        switch state {
        case .running(let day, let todayDone):
            todayDone ? "Day \(day) of \(ChallengeCatalog.days) done. See you tomorrow!" : "Day \(day) of \(ChallengeCatalog.days). Meet today's goal and keep the rule."
        case .missed(let day):
            "The challenge stopped on \(DayKey.date(for: day).formatted(.dateTime.weekday(.wide))). Start again whenever you like."
        case .finished:
            "All ten days done!"
        case nil:
            ""
        }
    }
}
