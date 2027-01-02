import SwiftUI

/// The words under the first breath: what comes, then the word and the seconds, then how it went.
struct TryOutPage: View {
    let player: PlayerModel

    var body: some View {
        let exercise = player.plan.segments[0].exercise
        VStack(spacing: Theme.Spacing.md) {
            switch player.state {
            case .ready:
                FirstRunPage(title: "Try \(exercise.name)", text: count) { EmptyView() }
                PatternLabels(exercise: exercise).card().unfolds(1)
                Text("It makes a soft sound. Close your eyes if you like.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                    .unfolds(2)
            case .running, .paused:
                TimelineView(.animation(paused: player.state != .running)) { _ in
                    PhaseWords(frame: player.frame, state: player.state)
                }
                .padding(.top, Theme.Spacing.lg)
            case .finished:
                FirstRunPage(title: "That is all it takes",
                             text: "A session is this, for a few minutes.") { EmptyView() }
            }
        }
        .sensoryFeedback(.impact(weight: .medium, intensity: 0.8), trigger: player.phaseChanges)
    }

    private var count: String {
        let breaths = player.plan.breaths
        return "\(breaths == 1 ? "One breath" : "Two breaths"), \(Int(player.plan.seconds.rounded())) seconds."
    }
}
