import Foundation

/// Where a session is at one instant. Everything in the player is read from this, so the bellows, the
/// word, the seconds, the sound and the haptics can never drift apart.
struct BreathFrame: Equatable {
    let segment: Int
    /// Breaths finished before this one, across all segments.
    let breaths: Int
    let phaseIndex: Int
    let phase: BreathPhase
    /// 0 to 1 through the current phase.
    let progress: Double
    /// How far the bellows is open, 0 to 1, eased.
    let level: Double
    let finished: Bool

    /// Changes whenever a new phase starts.
    var phaseKey: Int { (breaths * 16 + phaseIndex) * 64 + segment }

    /// How fast the bellows moves, 0 to 1. The reeds are as loud as this.
    var flow: Double {
        guard !finished, phase.kind == .inhale || phase.kind == .exhale else { return 0 }
        return sin(.pi * progress)
    }

    /// Seconds of this phase that are over, rounded down.
    var secondsDone: Int { Int(progress * phase.seconds) }
    var secondsLeft: Int { finished ? 0 : max(1, Int(ceil((1 - progress) * phase.seconds - 0.001))) }
}
