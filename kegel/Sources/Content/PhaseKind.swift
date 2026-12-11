import Foundation

/// What the body does during one phase of a routine. Decides the pulse size, colour and haptic.
enum PhaseKind: Sendable {
    case ready, squeeze, relax, inhale, exhale, work, rest

    var title: String {
        switch self {
        case .ready: "Get ready"
        case .squeeze: "Squeeze"
        case .relax: "Relax"
        case .inhale: "Breathe in"
        case .exhale: "Breathe out"
        case .work: "Go"
        case .rest: "Rest"
        }
    }

    /// The pulse closes for effort and opens for release.
    var isEffort: Bool {
        switch self {
        case .squeeze, .exhale, .work: true
        case .ready, .relax, .inhale, .rest: false
        }
    }

    /// Counts toward the rep total shown on the completion screen.
    var countsAsRep: Bool {
        self == .squeeze || self == .work || self == .exhale
    }
}
