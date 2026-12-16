import Foundation

enum FoodTexture: String, Choice {
    case raw, puree, steamed, boiled
    var title: String { self == .puree ? "Purée" : rawValue.capitalized }
    var icon: String {
        switch self {
        case .raw: "texture-raw"
        case .puree: "texture-puree"
        case .steamed: "texture-steamed"
        case .boiled: "texture-boiled"
        }
    }
}
