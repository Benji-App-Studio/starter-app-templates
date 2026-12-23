import Foundation

enum RoutineKind: String, CaseIterable, Sendable {
    case kegel, fitness, breathing

    var label: String {
        switch self {
        case .kegel: "Kegel"
        case .fitness: "Core"
        case .breathing: "Breathing"
        }
    }

    var symbol: String {
        switch self {
        case .kegel: "circle.circle"
        case .fitness: "figure.strengthtraining.functional"
        case .breathing: "wind"
        }
    }
}
