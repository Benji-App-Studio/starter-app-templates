import SwiftData
import SwiftUI

/// "My challenges": saved challenges with their progress, and Add a new challenge.
struct ChallengesSection: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Challenge.createdAt, order: .reverse) private var challenges: [Challenge]
    @Query private var slips: [Slip]
    @Query private var substitutes: [Substitute]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionTitle(title: "My challenges")
            TimelineView(.everyMinute) { timeline in
                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(challenges) { challenge in
                        ChallengeRow(
                            challenge: challenge,
                            progress: Tally.progress(of: challenge, profile: model.profile, slips: slips, substitutes: substitutes, now: timeline.date),
                            currencyCode: model.profile.currencyCode,
                            onEdit: { router.open(.challenge(editing: challenge.persistentModelID)) },
                            onDelete: { delete(challenge) }
                        )
                        .blownRow()
                    }
                }
            }
            Button(action: add) {
                HStack(spacing: Theme.Spacing.sm) {
                    IconWell(symbol: "target", tint: Theme.coral)
                    Text(challenges.isEmpty ? "Set my first challenge" : "Add a new challenge")
                        .font(Theme.Typeface.labelStrong)
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if isLocked { LockBadge() } else {
                        Image(systemName: "plus").foregroundStyle(Theme.secondary)
                    }
                }
                .card()
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
        }
    }

    private var isLocked: Bool {
        !model.entitled && challenges.count >= ProgramConfig.freeChallenges
    }

    private func delete(_ challenge: Challenge) {
        withAnimation(Motion.reduced(Motion.fill, reduceMotion: reduceMotion)) {
            context.delete(challenge)
            try? context.save()
        }
    }

    private func add() {
        router.open(isLocked ? .paywall : .challenge(editing: nil))
    }
}
