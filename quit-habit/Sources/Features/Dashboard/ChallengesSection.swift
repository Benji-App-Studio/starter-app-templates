import SwiftData
import SwiftUI

/// "My challenges": saved challenges with their progress, and Add a new challenge.
struct ChallengesSection: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(\.modelContext) private var context
    @Query(sort: \Challenge.createdAt, order: .reverse) private var challenges: [Challenge]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionTitle(title: "My challenges")
            SnapshotReader(tick: .seconds(30)) { math, _ in
                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(challenges) { challenge in
                        ChallengeRow(challenge: challenge, progress: challenge.progress(moneyPerDay: math.moneyPerDay, now: math.now),
                                     currencyCode: model.profile.currencyCode) { delete(challenge) }
                    }
                }
            }
            Button(action: add) {
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: "target")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(Theme.coral)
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
        context.delete(challenge)
        try? context.save()
    }

    private func add() {
        router.open(isLocked ? .paywall : .challenge)
    }
}
