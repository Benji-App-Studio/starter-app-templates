import Foundation

/// Where a breathing exercise stands after some seconds. Everything on the session page comes from the
/// time alone, so the words, the line and the sky can never run apart.
nonisolated struct BreathClock: Sendable {
    let exercise: BreathingExercise

    /// The phase, its place in the session, and the whole seconds left in it.
    func phase(at time: Double) -> (phase: BreathPhase, index: Int, secondsLeft: Int) {
        let cycle = Double(exercise.cycleSeconds)
        let time = min(max(0, time), Double(exercise.totalSeconds) - 0.001)
        var left = time.truncatingRemainder(dividingBy: cycle)
        let start = Int(time / cycle) * exercise.pattern.count
        for (offset, phase) in exercise.pattern.enumerated() {
            if left < Double(phase.seconds) {
                return (phase, start + offset, Int((Double(phase.seconds) - left).rounded(.up)))
            }
            left -= Double(phase.seconds)
        }
        return (exercise.pattern[0], start, exercise.pattern[0].seconds)
    }

    /// How full the lungs are, 0…1: up while breathing in, level while holding, down while breathing out.
    func level(at time: Double) -> Double {
        let cycle = Double(exercise.cycleSeconds)
        var left = time.truncatingRemainder(dividingBy: cycle)
        if left < 0 { left += cycle }
        var level = 0.0
        for phase in exercise.pattern {
            let seconds = Double(phase.seconds)
            let share = min(1, left / seconds)
            let eased = (1 - cos(share * .pi)) / 2
            switch phase {
            case .inhale: level = eased
            case .exhale: level = 1 - eased
            case .hold: break
            }
            if left < seconds { return level }
            left -= seconds
        }
        return level
    }
}
