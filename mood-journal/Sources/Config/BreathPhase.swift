import Foundation

/// One part of a breath.
struct BreathPhase {
    enum Kind { case breatheIn, hold, breatheOut }

    let kind: Kind
    let seconds: Int

    var word: String {
        switch kind {
        case .breatheIn: "Breathe in"
        case .hold: "Hold"
        case .breatheOut: "Breathe out"
        }
    }
}
