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
        case .walk: "icon-stroller"
        case .stretch: "icon-stretch"
        case .shower: "icon-shower"
        case .meditate: "icon-breathe"
        case .pelvicFloor: "icon-pelvic-floor"
        case .outside: "icon-tree"
        }
    }
}
