import Foundation

nonisolated enum BreathPhase: Hashable, Sendable {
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
}
