import Foundation

enum Intensity: String, Choice {
    case mild, moderate, severe
    /// The labels fit every mood: "Strong" reads right for happy and for sad.
    var title: String {
        switch self {
        case .mild: "Slight"
        case .moderate: "Medium"
        case .severe: "Strong"
        }
    }
    var icon: String {
        switch self {
        case .mild: "circle.dotted"
        case .moderate: "circle.lefthalf.filled"
        case .severe: "circle.fill"
        }
    }
}
