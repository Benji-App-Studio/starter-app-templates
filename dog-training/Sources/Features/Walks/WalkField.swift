import Foundation

/// Which value of a walk is being picked in the editor's bottom card.
enum WalkField: String, Identifiable {
    case start, duration, distance

    var id: String { rawValue }

    var title: String {
        switch self {
        case .start: "Start time"
        case .duration: "Duration"
        case .distance: "Distance"
        }
    }
}
