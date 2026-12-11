/// What the body does during one part of a breath.
enum PhaseKind: String, Sendable {
    case inhale, hold, exhale, rest

    var label: String {
        switch self {
        case .inhale: "Breathe in"
        case .hold: "Hold"
        case .exhale: "Breathe out"
        case .rest: "Rest"
        }
    }

    /// The word the spoken cue says.
    var spoken: String {
        switch self {
        case .inhale: "In"
        case .hold: "Hold"
        case .exhale: "Out"
        case .rest: "Rest"
        }
    }

    var short: String {
        switch self {
        case .inhale: "in"
        case .hold: "hold"
        case .exhale: "out"
        case .rest: "rest"
        }
    }
}
