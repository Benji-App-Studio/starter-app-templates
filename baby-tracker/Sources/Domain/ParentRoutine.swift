import Foundation

enum ParentRoutine: String, Choice {
    case walk, stretch, shower, meditate, pelvicFloor, outside
    var title: String {
        switch self {
        case .walk: "Walk"
        case .stretch: "Stretch"
        case .shower: "Shower"
        case .meditate: "Breathe"
        case .pelvicFloor: "Pelvic floor"
        case .outside: "Fresh air"
        }
    }
    var icon: String {
        switch self {
        case .walk: "figure.walk"
        case .stretch: "figure.flexibility"
        case .shower: "shower"
        case .meditate: "wind"
        case .pelvicFloor: "figure.core.training"
        case .outside: "tree"
        }
    }
}
