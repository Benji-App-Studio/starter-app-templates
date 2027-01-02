import SwiftUI

/// The instrument while one long breath out is measured: it opens as you fill up, and closes for as long
/// as your finger says that you still breathe out.
struct LongBreathInstrument: View {
    let measure: LongBreath
    let paper: BellowsPaper

    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var level = PaperedConcertina.rest

    var body: some View {
        TimelineView(.animation(paused: measure.step != .out)) { _ in
            let now = measure.step == .out ? closing : level
            PaperedConcertina(level: reduceMotion ? 0.55 : now, paper: paper, lit: reduceMotion ? now : nil)
        }
        .onChange(of: measure.step, initial: true) { _, step in follow(step) }
        .onChange(of: scenePhase) { _, phase in if phase != .active { measure.interrupt() } }
        .onDisappear { measure.reset() }
    }

    /// It never closes before you let go, it only gets slower.
    private var closing: Double { max(0.02, exp(-measure.running / 11)) }

    private func follow(_ step: LongBreath.Step) {
        switch step {
        case .breatheIn: withAnimation(.easeInOut(duration: LongBreath.breathIn)) { level = 1 }
        case .press: withAnimation(Motion.step) { level = 1 }
        case .ready, .done: withAnimation(Motion.step) { level = PaperedConcertina.rest }
        case .out: break
        }
    }
}
