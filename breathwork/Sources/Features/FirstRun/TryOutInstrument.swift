import SwiftUI

/// The instrument while you try your first breath.
struct TryOutInstrument: View {
    let player: PlayerModel
    let paper: BellowsPaper
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(paused: player.state != .running)) { _ in
            let level = player.state == .ready || player.state == .finished ? PaperedConcertina.rest : player.frame.level
            PaperedConcertina(level: reduceMotion ? 0.55 : level, paper: paper, lit: reduceMotion ? level : nil)
                .animation(Motion.step, value: player.state)
        }
        .onChange(of: scenePhase) { _, phase in if phase != .active { player.pause() } }
        .onDisappear { player.stop() }
    }
}
