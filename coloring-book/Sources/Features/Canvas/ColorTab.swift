import Foundation

/// The tabs along the bottom of the color sheet.
enum ColorTab: String, CaseIterable, Identifiable {
    case palettes, mine, wheel, outline

    var id: String { rawValue }

    var title: String {
        switch self {
        case .palettes: "Palettes"
        case .mine: "My Colors"
        case .wheel: "Color Wheel"
        case .outline: "Outline"
        }
    }

    var symbol: String {
        switch self {
        case .palettes: "paintpalette"
        case .mine: "person"
        case .wheel: "sun.max"
        case .outline: "circle.dashed"
        }
    }
}
