import Foundation

enum FoodTexture: String, Choice {
    case raw, puree, steamed, boiled
    var title: String { self == .puree ? "Purée" : rawValue.capitalized }
    var icon: String {
        switch self {
        case .raw: "leaf"
        case .puree: "drop"
        case .steamed: "cloud"
        case .boiled: "flame"
        }
    }
}
