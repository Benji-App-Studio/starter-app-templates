import SwiftUI

/// Your first stretch while it runs: the same words and the same clock as in a class.
struct FirstStretchScreen: View {
    let player: ClassPlayer

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            if let part = player.part {
                PoseWords(part: part, caption: player.coach.caption)
                    .risesIn(8)
                HoldRing(player: player)
                    .risesIn(9)
                PlayerPill(title: part.kind == .hold ? "End here" : "I'm in position") { player.moveOn() }
                    .dynamicTypeSize(...Theme.denseTypeLimit)
                    .risesIn(10)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.xl)
        .environment(\.colorScheme, .dark)
        .sensoryFeedback(.impact(weight: .light, intensity: 0.6), trigger: player.secondsLeft) { _, new in
            !player.isPaused && player.part?.kind == .hold && (1...3).contains(new)
        }
    }
}
