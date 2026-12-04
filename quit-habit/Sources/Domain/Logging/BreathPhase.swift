import Foundation

nonisolated enum BreathPhase: Equatable, Sendable {
    case inhale(Int), hold(Int), exhale(Int)

    var seconds: Int {
        switch self {
        case .inhale(let s), .hold(let s), .exhale(let s): s
        }
    }

    var instruction: String {
        switch self {
        case .inhale: "Breathe in"
        case .hold: "Hold"
        case .exhale: "Breathe out"
        }
    }

    /// The circle's size at the end of the phase: full after breathing in, small after breathing out.
    func endScale(from current: Double, resting: Double) -> Double {
        switch self {
        case .inhale: 1
        case .exhale: resting
        case .hold: current
        }
    }
}
