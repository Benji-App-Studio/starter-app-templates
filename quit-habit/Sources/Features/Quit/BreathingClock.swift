import Foundation

/// Turns whole seconds since the breathing started into the phase, the countdown and the round.
nonisolated struct BreathingClock: Equatable {
    static let rounds = 4
    static let roundSeconds = BreathPhase.allCases.reduce(0) { $0 + $1.seconds }
    /// Four rounds of 14 s: just under a minute.
    static let totalSeconds = rounds * roundSeconds

    let phase: BreathPhase
    let secondsLeft: Int
    let round: Int

    init(elapsed: Int) {
        let inRound = elapsed % Self.roundSeconds
        var phaseStart = 0
        var current = BreathPhase.breatheIn
        for candidate in BreathPhase.allCases {
            if inRound < phaseStart + candidate.seconds {
                current = candidate
                break
            }
            phaseStart += candidate.seconds
        }
        phase = current
        secondsLeft = current.seconds - (inRound - phaseStart)
        round = min(Self.rounds, elapsed / Self.roundSeconds + 1)
    }
}
