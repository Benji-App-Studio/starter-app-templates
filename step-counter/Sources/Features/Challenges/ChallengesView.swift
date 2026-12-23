import SwiftData
import SwiftUI

/// Every personal challenge: the ones running first, then the rest.
struct ChallengesView: View {
    @Query private var days: [DayActivity]
    @Query(sort: \ChallengeRun.startDay, order: .reverse) private var runs: [ChallengeRun]

    private var index: ActivityIndex { ActivityIndex(days: days) }

    private func progress(for challenge: Challenge) -> ChallengeProgress? {
        runs.first { $0.challengeID == challenge.id }
            .map { ChallengeProgress(run: $0, challenge: challenge, index: index) }
    }

    var body: some View {
        let entries = ChallengeCatalog.all.map { ($0, progress(for: $0)) }
        let running = entries.filter { $0.1?.state == .active }
        let others = entries.filter { $0.1?.state != .active }
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("Personal goals that run on this phone. No sign-up, no leaderboard.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                if !running.isEmpty {
                    SectionHeader(title: "Running")
                    list(running)
                }
                SectionHeader(title: running.isEmpty ? "Pick one" : "More challenges")
                list(others)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
        }
        .background(Theme.background)
        .navigationTitle("Challenges")
    }

    private func list(_ entries: [(Challenge, ChallengeProgress?)]) -> some View {
        VStack(spacing: Theme.Spacing.sm) {
            ForEach(entries, id: \.0.id) { challenge, progress in
                NavigationLink {
                    ChallengeDetailView(challenge: challenge)
                } label: {
                    ChallengeRow(challenge: challenge, progress: progress)
                }
                .buttonStyle(CardPressStyle())
            }
        }
    }
}
