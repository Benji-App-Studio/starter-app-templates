import Foundation

/// One part of a breathing round: 4 s in, 4 s hold, 6 s out.
nonisolated enum BreathPhase: CaseIterable {
    case breatheIn, hold, breatheOut

    var seconds: Int {
        switch self {
        case .breatheIn: 4
        case .hold: 4
        case .breatheOut: 6
        }
    }

    var label: String {
        switch self {
        case .breatheIn: "Breathe in"
        case .hold: "Hold"
        case .breatheOut: "Breathe out"
        }
    }
}
