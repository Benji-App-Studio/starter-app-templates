import Foundation

enum Intensity: String, Choice {
    case mild, moderate, severe
    var title: String { rawValue.capitalized }
    var icon: String {
        switch self {
        case .mild: "circle.dotted"
        case .moderate: "circle.lefthalf.filled"
        case .severe: "circle.fill"
        }
    }
}
