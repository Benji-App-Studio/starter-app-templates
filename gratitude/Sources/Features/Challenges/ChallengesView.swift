import SwiftData
import SwiftUI

/// The active challenge with its progress, then every bundled challenge. One runs at a time;
/// Premium challenges open the paywall on the free plan.
struct ChallengesView: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Query(sort: \ChallengeRun.startedAt, order: .reverse) private var runs: [ChallengeRun]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                if let run = active, let challenge = run.challenge {
                    SectionHeader(title: "Your challenge")
                    NavigationLink(value: challenge) {
                        ActiveChallengeCard(run: run, challenge: challenge)
                    }
                    .buttonStyle(PressStyle(scale: 0.98))
                }
                SectionHeader(title: active == nil ? "Pick a challenge" : "More challenges")
                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(ChallengeLibrary.all.filter { $0.id != active?.challengeID }) { challenge in
                        let isLocked = !challenge.isFree && !model.isPremium
                        Group {
                            if isLocked {
                                Button { router.showsPaywall = true } label: {
                                    ChallengeRow(challenge: challenge, isLocked: true, isCompleted: false)
                                }
                            } else {
                                NavigationLink(value: challenge) {
                                    ChallengeRow(challenge: challenge, isLocked: false, isCompleted: completed.contains(challenge.id))
                                }
                            }
                        }
                        .buttonStyle(PressStyle(scale: 0.98))
                    }
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Backdrop())
        .navigationTitle("Challenges")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(for: Challenge.self) { challenge in
            ChallengeDetailView(challenge: challenge)
        }
        .navigationDestination(for: ChallengeDayRoute.self) { route in
            if let challenge = ChallengeLibrary.all.first(where: { $0.id == route.challengeID }) {
                ChallengeDayView(challenge: challenge, day: route.day)
            }
        }
    }

    private var active: ChallengeRun? {
        runs.first(where: \.isActive)
    }

    private var completed: Set<String> {
        Set(runs.filter(\.isFinished).map(\.challengeID))
    }
}
