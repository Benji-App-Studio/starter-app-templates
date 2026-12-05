import Foundation

enum FoodAmount: String, Choice {
    case all, some, little, none
    var title: String {
        switch self {
        case .all: "All"
        case .some: "Some"
        case .little: "A Little"
        case .none: "None"
        }
    }
    var icon: String {
        switch self {
        case .all: "circle.fill"
        case .some: "circle.lefthalf.filled"
        case .little: "circle.bottomhalf.filled"
        case .none: "circle"
        }
    }
}
